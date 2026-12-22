
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  final double latitude;
  final double longitude;

  WeatherService({
    required this.latitude,
    required this.longitude,
  });

  Future<WeatherModel> getCurrentWeather() async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': [
          'temperature_2m',
          'relative_humidity_2m',
          'apparent_temperature',
          'is_day',
          'weather_code',
          'wind_speed_10m',
        ].join(','),
        'timezone': 'Asia/Beirut',
      },
    );

    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception(
          'Weather API error: ${response.statusCode}',
        );
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic> ||
          data['current'] is! Map<String, dynamic>) {
        throw Exception('Invalid weather response');
      }

      return WeatherModel.fromJson(data['current']);
    } catch (e) {
      throw Exception('Unable to load weather: $e');
    }
  }
}
