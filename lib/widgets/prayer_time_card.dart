
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/prayer_times_model.dart';
import '../services/prayer_times_service.dart';

class PrayerTimeCard extends StatefulWidget {
  const PrayerTimeCard({super.key});

  @override
  State<PrayerTimeCard> createState() => _PrayerTimeCardState();
}

class _PrayerTimeCardState extends State<PrayerTimeCard> {
  static const Color primaryColor = Color(0xFF014A46);

  final PrayerTimesService _service = PrayerTimesService();

  List<PrayerTimesModel> _prayerDays = [];

  Timer? _timer;

  DateTime _now = DateTime.now();

  bool _isLoading = true;
  bool _isFetching = false;
  String? _errorMessage;
  String _loadedDate = '';

  @override
  void initState() {
    super.initState();

    _loadPrayerTimes();

    // Update the local clock and check for the next prayer.
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!mounted) return;

        final currentTime = DateTime.now();

        setState(() {
          _now = currentTime;
        });

        // Refresh timings when the date changes.
        if (_dateKey(currentTime) != _loadedDate) {
          _loadPrayerTimes();
        }
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  Future<void> _loadPrayerTimes() async {
    if (_isFetching) return;

    _isFetching = true;

    try {
      final results = await _service.fetchTodayAndTomorrow();

      if (!mounted) return;

      setState(() {
        _prayerDays = results;
        _loadedDate = _dateKey(DateTime.now());
        _now = DateTime.now();
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error.toString();
      });
    } finally {
      _isFetching = false;
    }
  }

  String _getPrayerName(PrayerName prayer, bool isArabic) {
    if (isArabic) {
      switch (prayer) {
        case PrayerName.fajr:
          return 'الفجر';
        case PrayerName.dhuhr:
          return 'الظهر';
        case PrayerName.asr:
          return 'العصر';
        case PrayerName.maghrib:
          return 'المغرب';
        case PrayerName.isha:
          return 'العشاء';
      }
    }

    switch (prayer) {
      case PrayerName.fajr:
        return 'Fajr';
      case PrayerName.dhuhr:
        return 'Dhuhr';
      case PrayerName.asr:
        return 'Asr';
      case PrayerName.maghrib:
        return 'Maghrib';
      case PrayerName.isha:
        return 'Isha';
    }
  }

 String _formatPrayerTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');

  return '$hour:$minute';
}
  _NextPrayer? _getNextPrayer() {
    if (_prayerDays.isEmpty) return null;

    const prayerOrder = [
      PrayerName.fajr,
      PrayerName.dhuhr,
      PrayerName.asr,
      PrayerName.maghrib,
      PrayerName.isha,
    ];

    // Find the next prayer today.
    final today = _prayerDays.first;

    for (final prayer in prayerOrder) {
      final prayerTime = today.times[prayer];

      if (prayerTime != null && prayerTime.isAfter(_now)) {
        return _NextPrayer(
          name: prayer,
          time: prayerTime,
        );
      }
    }

    // If all prayers have passed, show tomorrow's Fajr.
    if (_prayerDays.length > 1) {
      final tomorrow = _prayerDays[1];
      final fajrTime = tomorrow.times[PrayerName.fajr];

      if (fajrTime != null) {
        return _NextPrayer(
          name: PrayerName.fajr,
          time: fajrTime,
        );
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    final nextPrayer = _getNextPrayer();

    final heading = _isLoading && _prayerDays.isEmpty
        ? (isArabic ? 'جاري تحميل المواقيت' : 'Loading prayer times')
        : _errorMessage != null && _prayerDays.isEmpty
            ? (isArabic ? 'تعذر تحميل المواقيت' : 'Prayer times unavailable')
            : nextPrayer == null
                ? (isArabic ? 'المواقيت غير متاحة' : 'Times unavailable')
                : isArabic
                    ? 'التالي: ${_getPrayerName(nextPrayer.name, true)}'
                    : 'Next: ${_getPrayerName(nextPrayer.name, false)}';

    final value = nextPrayer == null
        ? '--:--'
        : _formatPrayerTime(nextPrayer.time);

    // Keep the original card design.
    return Expanded(
      child: Container(
        height: 115,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.13),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              Icons.mosque_rounded,
              color: primaryColor,
              size: 43,
            ),
          ],
        ),
      ),
    );
  }
}

class _NextPrayer {
  final PrayerName name;
  final DateTime time;

  const _NextPrayer({
    required this.name,
    required this.time,
  });
}
