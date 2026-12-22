
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/prayer_times_model.dart';

class PrayerTimesService {
  static const double latitude = 33.54954;
  static const double longitude = 35.85224;

  static const String baseUrl = 'api.aladhan.com';

  // Shafi'i method for Asr.
  static const int school = 0;

  Future<PrayerTimesModel> fetchPrayerTimes(DateTime date) async {
    final formattedDate =
        '${date.day.toString().padLeft(2, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.year}';

    final uri = Uri.https(
      baseUrl,
      '/v1/timings/$formattedDate',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'school': school.toString(),
        'timezonestring': 'Asia/Beirut',
      },
    );

    final response = await http.get(uri).timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load prayer times. '
        'Status code: ${response.statusCode}',
      );
    }

    final decodedResponse =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (decodedResponse['code'] != 200) {
      throw Exception('The prayer times service returned an error.');
    }

    final data = decodedResponse['data'] as Map<String, dynamic>;
    final timings = data['timings'] as Map<String, dynamic>;

    return PrayerTimesModel.fromApi(
      timings: timings,
      date: date,
    );
  }

  Future<List<PrayerTimesModel>> fetchTodayAndTomorrow() async {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final results = await Future.wait([
      fetchPrayerTimes(today),
      fetchPrayerTimes(tomorrow),
    ]);

    return results;
  }
}
