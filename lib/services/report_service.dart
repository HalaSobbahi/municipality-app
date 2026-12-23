
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/report_model.dart';

class ReportService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const String _bucketName = 'report-photos';

  Future<ReportModel> submitReport({
    required String category,
    required String description,
    required XFile photo,
    double? latitude,
    double? longitude,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('You must be logged in to submit a report.');
    }

    String? uploadedPhotoPath;

    try {
      // Read the selected image.
      final bytes = await photo.readAsBytes();

      // Create a unique file name.
      final extension = photo.name.contains('.')
          ? photo.name.split('.').last.toLowerCase()
          : 'jpg';

      final fileName =
          '${DateTime.now().microsecondsSinceEpoch}.$extension';

      // Keep the photo inside the current user's folder.
      uploadedPhotoPath = '${user.id}/$fileName';

      // Upload the photo to Supabase Storage.
      await _supabase.storage
          .from(_bucketName)
          .uploadBinary(
            uploadedPhotoPath,
            bytes,
            fileOptions: FileOptions(
              contentType: _getContentType(extension),
              upsert: false,
            ),
          );

      // Create the report model.
      final report = ReportModel(
        userId: user.id,
        category: category,
        description: description,
        photoUrls: [uploadedPhotoPath],
        latitude: latitude,
        longitude: longitude,
      );

      // Save the report in the database.
      final response = await _supabase
          .from('reports')
          .insert(report.toMap())
          .select()
          .single();

      debugPrint('Report submitted successfully.');

      return ReportModel.fromMap(response);
    } catch (error) {
      // Remove the uploaded photo if saving the report fails.
      if (uploadedPhotoPath != null) {
        try {
          await _supabase.storage
              .from(_bucketName)
              .remove([uploadedPhotoPath]);
        } catch (cleanupError) {
          debugPrint('Photo cleanup failed: $cleanupError');
        }
      }

      debugPrint('Report submission failed: $error');
      rethrow;
    }
  }

  String _getContentType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}
