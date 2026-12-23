
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  static const int maxPhotos = 4;

  // Approximate center of Kfardenis (Kfar Danis), Rashaya.
  static const LatLng villageCenter = LatLng(33.54917, 35.85306);

  // Approximate rectangular area. Replace with the official
  // village boundary when its coordinates are available.
  static final LatLngBounds villageBounds = LatLngBounds(
    const LatLng(33.537, 35.839),
    const LatLng(33.562, 35.867),
  );

  // Map tile URLs.
  static const String satelliteUrl =
      'https://services.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  static const String streetUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  final TextEditingController _descriptionController =
      TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  final SupabaseClient _supabase = Supabase.instance.client;

  final MapController _mapController = MapController();

  String? selectedCategory;
  bool includeLocation = false;

  // Satellite view is the default.
  bool isSatelliteView = true;

  final List<XFile> selectedImages = [];
  final List<Uint8List> selectedImageBytesList = [];

  LatLng? selectedLocation;

  bool isSubmitting = false;

  bool get hasPhoto => selectedImages.isNotEmpty;

  bool get canAddMorePhotos =>
      selectedImages.length < maxPhotos;

  bool get isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  List<Map<String, dynamic>> get categories => [
        {
          'value': 'water',
          'label': isArabic ? 'تسرّب مياه' : 'Water Leak',
          'icon': Icons.water_drop_rounded,
        },
        {
          'value': 'garbage',
          'label': isArabic ? 'نفايات' : 'Garbage',
          'icon': Icons.delete_rounded,
        },
        {
          'value': 'roads',
          'label': isArabic ? 'الطرقات' : 'Roads',
          'icon': Icons.add_road_rounded,
        },
        {
          'value': 'other',
          'label': isArabic ? 'أخرى' : 'Other',
          'icon': Icons.more_horiz_rounded,
        },
      ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void showMessage(String english, String arabic) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isArabic ? arabic : english),
      ),
    );
  }

  // Select multiple images.
  Future<void> pickImages() async {
    final int remainingSlots =
        maxPhotos - selectedImages.length;

    if (remainingSlots <= 0) return;

    try {
      final List<XFile> images =
          await _imagePicker.pickMultiImage(
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (images.isEmpty) return;

      final List<XFile> imagesToAdd =
          images.take(remainingSlots).toList();

      final List<Uint8List> bytesToAdd = [];

      for (final image in imagesToAdd) {
        bytesToAdd.add(await image.readAsBytes());
      }

      if (!mounted) return;

      setState(() {
        selectedImages.addAll(imagesToAdd);
        selectedImageBytesList.addAll(bytesToAdd);
      });

      if (images.length > remainingSlots) {
        showMessage(
          'You can add a maximum of 4 photos',
          'يمكنك إضافة 4 صور كحد أقصى',
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Could not select photos',
        'تعذّر اختيار الصور',
      );

      debugPrint('Image selection error: $e');
    }
  }

  void removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
      selectedImageBytesList.removeAt(index);
    });
  }

  // Accept only points inside the approximate village rectangle.
  void selectMapLocation(TapPosition tapPosition, LatLng point) {
    if (!villageBounds.contains(point)) {
      showMessage(
        'Please select a location inside Kfardenis village.',
        'يرجى اختيار موقع داخل بلدة كفردينس.',
      );
      return;
    }

    setState(() {
      selectedLocation = point;
    });
  }

  // Switch between satellite and street map.
  void changeMapView(bool satellite) {
    setState(() {
      isSatelliteView = satellite;
    });
  }

  // Submit complaint to Supabase.
  Future<void> submitReport() async {
    if (selectedCategory == null) {
      showMessage(
        'Please select an issue category',
        'يرجى اختيار فئة الشكوى',
      );
      return;
    }

    if (selectedImages.isEmpty) {
      showMessage(
        'Please add at least one photo of the issue',
        'يرجى إضافة صورة واحدة على الأقل للمشكلة',
      );
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      showMessage(
        'Please describe the issue',
        'يرجى كتابة تفاصيل الشكوى',
      );
      return;
    }

    if (includeLocation && selectedLocation == null) {
      showMessage(
        'Please tap the map to select the issue location.',
        'يرجى الضغط على الخريطة لتحديد موقع المشكلة.',
      );
      return;
    }

    final user = _supabase.auth.currentUser;

    if (user == null) {
      showMessage(
        'Please log in first',
        'يرجى تسجيل الدخول أولاً',
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final List<String> uploadedPhotoPaths = [];

    try {
      // 1. Upload photos to Supabase Storage.
      for (int i = 0; i < selectedImages.length; i++) {
        final XFile image = selectedImages[i];
        final Uint8List imageBytes =
            selectedImageBytesList[i];

        final String extension =
            image.name.contains('.')
                ? image.name.split('.').last.toLowerCase()
                : 'jpg';

        final String contentType = switch (extension) {
          'png' => 'image/png',
          'webp' => 'image/webp',
          'gif' => 'image/gif',
          'jpg' || 'jpeg' => 'image/jpeg',
          _ => 'image/jpeg',
        };

        final String photoPath =
            '${user.id}/${DateTime.now().microsecondsSinceEpoch}_$i.$extension';

        await _supabase.storage
            .from('report-photos')
            .uploadBinary(
              photoPath,
              imageBytes,
              fileOptions: FileOptions(
                contentType: contentType,
              ),
            );

        uploadedPhotoPaths.add(photoPath);
      }

      // 2. Insert complaint and optional coordinates.
      await _supabase.from('reports').insert({
        'user_id': user.id,
        'category': selectedCategory,
        'description': _descriptionController.text.trim(),
        'photo_urls': uploadedPhotoPaths,
        'status': 'pending',
        'latitude':
            includeLocation ? selectedLocation!.latitude : null,
        'longitude':
            includeLocation ? selectedLocation!.longitude : null,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تم إرسال شكواك بنجاح'
                : 'Your complaint was submitted successfully',
          ),
          backgroundColor: primaryColor,
        ),
      );

      // 3. Reset form.
      setState(() {
        selectedCategory = null;
        selectedImages.clear();
        selectedImageBytesList.clear();
        includeLocation = false;
        selectedLocation = null;
        _descriptionController.clear();
      });
    } catch (e) {
      debugPrint('SUBMIT COMPLAINT ERROR: $e');

      // Remove uploaded photos if submission fails.
      if (uploadedPhotoPaths.isNotEmpty) {
        try {
          await _supabase.storage
              .from('report-photos')
              .remove(uploadedPhotoPaths);
        } catch (cleanupError) {
          debugPrint('PHOTO CLEANUP ERROR: $cleanupError');
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error: $e',
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: Colors.red.shade800,
          duration: const Duration(seconds: 10),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  // Section heading.
  Widget buildSectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: primaryColor,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: TextStyle(
              color: primaryColor.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  // Category selection.
  Widget buildCategorySelection() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 11,
        crossAxisSpacing: 11,
        childAspectRatio: 3.1,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final isSelected =
            selectedCategory == category['value'];

        return InkWell(
          onTap: isSubmitting
              ? null
              : () {
                  setState(() {
                    selectedCategory = category['value'];
                  });
                },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isSelected ? primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? primaryColor
                    : primaryColor.withValues(alpha: 0.12),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  category['icon'],
                  color: isSelected ? Colors.white : primaryColor,
                  size: 21,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    category['label'],
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Photo upload section.
  Widget buildPhotoSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          if (hasPhoto) ...[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: selectedImageBytesList.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        selectedImageBytesList[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: isSubmitting
                              ? null
                              : () => removeImage(index),
                          customBorder: const CircleBorder(),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${index + 1}/$maxPhotos',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ] else ...[
            Icon(
              Icons.cloud_upload_outlined,
              size: 35,
              color: primaryColor.withValues(alpha: 0.7),
            ),
          ],
          const SizedBox(height: 9),
          Text(
            hasPhoto
                ? (isArabic
                    ? 'تم اختيار ${selectedImages.length} من 4 صور'
                    : '${selectedImages.length} of 4 photos selected')
                : (isArabic
                    ? 'أضف صوراً للمشكلة'
                    : 'Add photos of the issue'),
            style: const TextStyle(
              color: primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isArabic
                ? 'يمكنك إضافة صورة واحدة على الأقل، وبحد أقصى 4 صور'
                : 'Add at least 1 photo and up to 4 photos',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primaryColor.withValues(alpha: 0.55),
              fontSize: 11,
            ),
          ),
          if (canAddMorePhotos) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: isSubmitting ? null : pickImages,
              icon: const Icon(
                Icons.add_a_photo_rounded,
                size: 18,
              ),
              label: Text(
                isArabic
                    ? (hasPhoto ? 'إضافة صور أخرى' : 'إضافة صور')
                    : (hasPhoto ? 'Add More Photos' : 'Add Photos'),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryColor,
                side: const BorderSide(color: primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text(
              isArabic
                  ? 'وصلت إلى الحد الأقصى: 4 صور'
                  : 'Maximum of 4 photos reached',
              style: const TextStyle(
                color: primaryColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Satellite / street map selector.
  Widget buildMapTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Expanded(
            child: _mapTypeButton(
              label: isArabic ? 'قمر صناعي' : 'Satellite',
              icon: Icons.satellite_alt_rounded,
              selected: isSatelliteView,
              onTap: () => changeMapView(true),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: _mapTypeButton(
              label: isArabic ? 'خريطة الشوارع' : 'Street Map',
              icon: Icons.map_rounded,
              selected: !isSatelliteView,
              onTap: () => changeMapView(false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapTypeButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isSubmitting ? null : onTap,
      borderRadius: BorderRadius.circular(9),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 7,
        ),
        decoration: BoxDecoration(
          color: selected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? Colors.white : primaryColor,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : primaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Interactive location section.
  Widget buildLocationSection() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: primaryColor,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic ? 'تحديد الموقع' : 'Add Location',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                isArabic ? 'اختياري' : 'Optional',
                style: TextStyle(
                  color: primaryColor.withValues(alpha: 0.55),
                  fontSize: 11,
                ),
              ),
              Switch(
                value: includeLocation,
                activeThumbColor: primaryColor,
                onChanged: isSubmitting
                    ? null
                    : (value) {
                        setState(() {
                          includeLocation = value;

                          if (!value) {
                            selectedLocation = null;
                          }
                        });
                      },
              ),
            ],
          ),

          if (includeLocation) ...[
            const SizedBox(height: 10),

            Text(
              isArabic
                  ? 'اختر نوع الخريطة، ثم اضغط على موقع المشكلة داخل كفردينس.'
                  : 'Choose a map type, then tap the issue location inside Kfardenis.',
              style: TextStyle(
                color: primaryColor.withValues(alpha: 0.7),
                fontSize: 12,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 12),

            // Satellite / street map toggle.
            buildMapTypeSelector(),

            const SizedBox(height: 12),

            // Map.
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: SizedBox(
                height: 260,
                width: double.infinity,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: villageCenter,
                    initialZoom: 15,
                    minZoom: 13,
                    maxZoom: 19,
                    cameraConstraint:
                        CameraConstraint.containCenter(
                      bounds: villageBounds,
                    ),
                    onTap: selectMapLocation,
                  ),
                  children: [
                    // Satellite or street tiles.
                    TileLayer(
                      key: ValueKey(isSatelliteView),
                      urlTemplate: isSatelliteView
                          ? satelliteUrl
                          : streetUrl,
                      userAgentPackageName:
                          'com.example.municipality_app',
                      maxZoom: 19,
                    ),

                    // Selected location marker.
                    if (selectedLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: selectedLocation!,
                            width: 45,
                            height: 50,
                            alignment: Alignment.topCenter,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 45,
                            ),
                          ),
                        ],
                      ),

                    // Correct map attribution.
                    RichAttributionWidget(
                      attributions: [
                        if (isSatelliteView)
                          const TextSourceAttribution(
                            'Tiles © Esri',
                          )
                        else
                          const TextSourceAttribution(
                            '© OpenStreetMap contributors',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Selected coordinates.
            if (selectedLocation != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: primaryColor,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic
                                ? 'تم تحديد الموقع'
                                : 'Location selected',
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${selectedLocation!.latitude.toStringAsFixed(6)}, '
                            '${selectedLocation!.longitude.toStringAsFixed(6)}',
                            style: TextStyle(
                              color: primaryColor.withValues(alpha: 0.75),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: isSubmitting
                          ? null
                          : () {
                              setState(() {
                                selectedLocation = null;
                              });
                            },
                      tooltip: isArabic
                          ? 'إزالة الموقع'
                          : 'Remove location',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: primaryColor,
                        size: 19,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E6),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.touch_app_rounded,
                      color: Color(0xFF9A6B16),
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'اضغط على الخريطة لوضع علامة على موقع المشكلة.'
                            : 'Tap the map to place a marker at the issue location.',
                        style: const TextStyle(
                          color: Color(0xFF805B19),
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 8),

            Text(
              isArabic
                  ? 'يمكنك تحريك الخريطة وتكبيرها لتحديد الموقع بدقة.'
                  : 'Move and zoom the map to select the location accurately.',
              style: TextStyle(
                color: primaryColor.withValues(alpha: 0.55),
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.only(
                left: 30,
                bottom: 4,
              ),
              child: Text(
                isArabic
                    ? 'يمكنك إضافة موقع المشكلة لمساعدة البلدية في الوصول إليها.'
                    : 'Adding the issue location can help the municipality find it.',
                style: TextStyle(
                  color: primaryColor.withValues(alpha: 0.6),
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Description field.
  Widget buildDescriptionField() {
    return TextField(
      controller: _descriptionController,
      maxLines: 5,
      minLines: 4,
      textAlignVertical: TextAlignVertical.top,
      style: const TextStyle(
        color: primaryColor,
        fontSize: 13,
      ),
      decoration: InputDecoration(
        hintText: isArabic
            ? 'اشرح المشكلة بالتفصيل...'
            : 'Describe what happened and provide any helpful details...',
        hintStyle: TextStyle(
          color: primaryColor.withValues(alpha: 0.4),
          fontSize: 12,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: primaryColor.withValues(alpha: 0.12),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: primaryColor.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  // What happens next section.
  Widget buildNextStepsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: primaryColor,
            size: 23,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'ماذا يحدث بعد ذلك؟'
                      : 'What happens next?',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  isArabic
                      ? 'ستتم مراجعة شكواك من قبل البلدية، وسيتم اتخاذ الإجراءات المناسبة لمتابعة المشكلة ومعالجتها.'
                      : 'Your complaint will be reviewed by the municipality. The team will assess the issue and take the appropriate steps to address it.',
                  style: TextStyle(
                    color: primaryColor.withValues(alpha: 0.75),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? 'تقديم شكوى' : 'Report an Issue',
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                isArabic
                    ? 'ساعدنا في الحفاظ على بلدتنا نظيفة وآمنة. أخبرنا عن أي مشكلة تحتاج إلى اهتمام البلدية.'
                    : 'Help us keep our village clean and safe. Let us know about any issue that needs the municipality’s attention.',
                style: TextStyle(
                  color: primaryColor.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 27),

              // 1. Category.
              buildSectionTitle(
                isArabic
                    ? '1. فئة المشكلة *'
                    : '1. Issue Category *',
                subtitle: isArabic
                    ? 'اختر الفئة التي تصف المشكلة'
                    : 'Select the category that best describes the issue',
              ),
              const SizedBox(height: 13),
              buildCategorySelection(),
              const SizedBox(height: 25),

              // 2. Photos.
              buildSectionTitle(
                isArabic
                    ? '2. إضافة الصور *'
                    : '2. Upload Photos *',
                subtitle: isArabic
                    ? 'أضف صورة واحدة على الأقل (4 صور كحد أقصى)'
                    : 'Attach at least one photo (maximum 4 photos)',
              ),
              const SizedBox(height: 13),
              buildPhotoSection(),
              const SizedBox(height: 25),

              // 3. Location.
              buildSectionTitle(
                isArabic
                    ? '3. موقع المشكلة'
                    : '3. Issue Location',
                subtitle: isArabic
                    ? 'اختياري - يمكنك تحديد موقع المشكلة على الخريطة'
                    : 'Optional - You can mark the issue on the map',
              ),
              const SizedBox(height: 13),
              buildLocationSection(),
              const SizedBox(height: 25),

              // 4. Description.
              buildSectionTitle(
                isArabic
                    ? '4. تفاصيل الشكوى *'
                    : '4. Complaint Details *',
                subtitle: isArabic
                    ? 'أخبرنا بما حدث'
                    : 'Tell us what happened',
              ),
              const SizedBox(height: 13),
              buildDescriptionField(),
              const SizedBox(height: 25),

              buildNextStepsCard(),
              const SizedBox(height: 25),

              // Submit button.
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        primaryColor.withValues(alpha: 0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.send_rounded,
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isArabic
                                  ? 'إرسال الشكوى'
                                  : 'Submit Complaint',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
