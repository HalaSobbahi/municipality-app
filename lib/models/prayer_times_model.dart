
enum PrayerName {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

class PrayerTimesModel {
  final DateTime date;
  final Map<PrayerName, DateTime> times;

  const PrayerTimesModel({
    required this.date,
    required this.times,
  });

  factory PrayerTimesModel.fromApi({
    required Map<String, dynamic> timings,
    required DateTime date,
  }) {
    DateTime parseTime(String value) {
      // API values may include a timezone suffix.
      // We only need the HH:mm portion for the selected date.
      final cleanValue = value.trim().substring(0, 5);
      final parts = cleanValue.split(':');

      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      return DateTime(
        date.year,
        date.month,
        date.day,
        hour,
        minute,
      );
    }

    return PrayerTimesModel(
      date: DateTime(date.year, date.month, date.day),
      times: {
        PrayerName.fajr: parseTime(timings['Fajr']),
        PrayerName.dhuhr: parseTime(timings['Dhuhr']),
        PrayerName.asr: parseTime(timings['Asr']),
        PrayerName.maghrib: parseTime(timings['Maghrib']),
        PrayerName.isha: parseTime(timings['Isha']),
      },
    );
  }
}
