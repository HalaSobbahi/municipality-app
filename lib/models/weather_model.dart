
class WeatherModel {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final bool isDay;
  final String time;

  const WeatherModel({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.isDay,
    required this.time,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperature: (json['temperature_2m'] as num).toDouble(),
      feelsLike: (json['apparent_temperature'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).toInt(),
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
      weatherCode: (json['weather_code'] as num).toInt(),
      isDay: (json['is_day'] as num).toInt() == 1,
      time: json['time'] as String,
    );
  }

  String description(bool isArabic) {
    if (weatherCode == 0) {
      return isArabic ? 'سماء صافية' : 'Clear sky';
    }

    if (weatherCode == 1) {
      return isArabic ? 'غائم جزئياً' : 'Mainly clear';
    }

    if (weatherCode == 2) {
      return isArabic ? 'غائم جزئياً' : 'Partly cloudy';
    }

    if (weatherCode == 3) {
      return isArabic ? 'غائم' : 'Overcast';
    }

    if (weatherCode == 45 || weatherCode == 48) {
      return isArabic ? 'ضباب' : 'Fog';
    }

    if (weatherCode >= 51 && weatherCode <= 57) {
      return isArabic ? 'رذاذ' : 'Drizzle';
    }

    if (weatherCode >= 61 && weatherCode <= 67) {
      return isArabic ? 'أمطار' : 'Rain';
    }

    if (weatherCode >= 71 && weatherCode <= 77) {
      return isArabic ? 'تساقط الثلوج' : 'Snowfall';
    }

    if (weatherCode >= 80 && weatherCode <= 82) {
      return isArabic ? 'زخات مطر' : 'Rain showers';
    }

    if (weatherCode == 85 || weatherCode == 86) {
      return isArabic ? 'زخات ثلجية' : 'Snow showers';
    }

    if (weatherCode >= 95) {
      return isArabic ? 'عواصف رعدية' : 'Thunderstorm';
    }

    return isArabic ? 'حالة الطقس' : 'Weather conditions';
  }
}
