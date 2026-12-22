
import 'dart:async';

import 'package:flutter/material.dart';

import '../services/water_distribution_service.dart';

class WaterDistributionCard extends StatefulWidget {
  const WaterDistributionCard({super.key});

  @override
  State<WaterDistributionCard> createState() =>
      _WaterDistributionCardState();
}

class _WaterDistributionCardState extends State<WaterDistributionCard> {
  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);
  static const Color activeColor = Color(0xFF087A4B);
  static const Color inactiveColor = Color(0xFFD97706);

  final WaterDistributionService _service =
      WaterDistributionService();

  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _error;
  Timer? _refreshTimer;

  bool get _isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();

    _loadData();

    // Automatically refresh every 30 seconds.
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _loadData(showLoading: false),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final result = await _service.fetchWaterDistribution();

      if (!mounted) return;

      setState(() {
        _data = result;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(dynamic value) {
    if (value == null) return '--';

    final date = DateTime.parse(value.toString()).toLocal();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _formatTime(dynamic value) {
    if (value == null) return '--';

    final date = DateTime.parse(value.toString()).toLocal();

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _isArabic;

    final isActive = _data?['is_active'] == true;
    final currentSector = _data?['current_sector']?.toString();

    final nextSchedule =
        _data?['next_schedule'] as Map<String, dynamic>?;

    final statusColor = isActive ? activeColor : inactiveColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.25),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER

          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Color(0xFF9AD9CE),
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  isArabic ? 'توزيع المياه' : 'Water Distribution',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // LOADING / ERROR / DATA

          if (_isLoading && _data == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              ),
            )
          else if (_error != null && _data == null)
            _buildError(isArabic)
          else ...[
            _buildCurrentStatus(
              isArabic: isArabic,
              isActive: isActive,
              statusColor: statusColor,
              currentSector: currentSector,
            ),

            const SizedBox(height: 14),

            _buildNextSchedule(
              isArabic: isArabic,
              schedule: nextSchedule,
            ),

            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                isArabic
                    ? 'تعذّر تحديث البيانات. يتم عرض آخر معلومات محفوظة.'
                    : 'Could not refresh. Showing the last available data.',
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.orange,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // CURRENT WATER DISTRIBUTION STATUS

  Widget _buildCurrentStatus({
    required bool isArabic,
    required bool isActive,
    required Color statusColor,
    required String? currentSector,
  }) {
    final sector = currentSector == null || currentSector.isEmpty
        ? (isArabic ? 'غير محدد' : 'Not specified')
        : currentSector;

    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.3),
          width: 1.3,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: const BorderRadiusDirectional.horizontal(
                start: Radius.circular(16),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isArabic ? 'الحالة الحالية' : 'CURRENT STATUS',
                  style: const TextStyle(
                    fontSize: 14,
                    color: primaryColor,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isActive
                      ? (isArabic ? 'نشط: $sector' : 'Active: $sector')
                      : (isArabic ? 'غير نشط' : 'Inactive'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: _StatusIndicator(color: statusColor),
          ),
        ],
      ),
    );
  }

  // NEXT WATER DISTRIBUTION

  Widget _buildNextSchedule({
    required bool isArabic,
    required Map<String, dynamic>? schedule,
  }) {
    if (schedule == null) {
      return Row(
        children: [
          const Icon(
            Icons.calendar_month_rounded,
            color: primaryColor,
            size: 21,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              isArabic
                  ? 'لا يوجد توزيع مياه مجدول حالياً'
                  : 'No upcoming water distribution scheduled',
              style: const TextStyle(
                fontSize: 13,
                color: primaryColor,
              ),
            ),
          ),
        ],
      );
    }

    final sector = schedule['sector']?.toString() ?? '--';
    final startAt = schedule['start_at'];
    final endAt = schedule['end_at'];

    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: primaryColor,
                size: 19,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isArabic ? 'التوزيع القادم' : 'NEXT DISTRIBUTION',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // SECTOR + DATE

          Row(
            children: [
              Expanded(
                child: _scheduleInfo(
                  icon: Icons.location_on_outlined,
                  label: isArabic ? 'القطاع' : 'SECTOR',
                  value: sector,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _scheduleInfo(
                  icon: Icons.calendar_today_rounded,
                  label: isArabic ? 'التاريخ' : 'DATE',
                  value: _formatDate(startAt),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // START TIME + END TIME

          Row(
            children: [
              Expanded(
                child: _scheduleInfo(
                  icon: Icons.play_circle_outline_rounded,
                  label: isArabic ? 'من الساعة' : 'STARTS',
                  value: _formatTime(startAt),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _scheduleInfo(
                  icon: Icons.stop_circle_outlined,
                  label: isArabic ? 'حتى الساعة' : 'ENDS',
                  value: _formatTime(endAt),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // COMPACT SCHEDULE DETAIL

  Widget _scheduleInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: primaryColor,
                size: 14,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primaryColor.withValues(alpha: 0.65),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ERROR STATE

  Widget _buildError(bool isArabic) {
    return Column(
      children: [
        const Icon(
          Icons.cloud_off_rounded,
          size: 35,
          color: Colors.grey,
        ),
        const SizedBox(height: 10),
        Text(
          isArabic
              ? 'تعذّر تحميل بيانات توزيع المياه'
              : 'Unable to load water distribution information',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: primaryColor,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () => _loadData(),
          icon: const Icon(Icons.refresh_rounded),
          label: Text(isArabic ? 'إعادة المحاولة' : 'Try again'),
        ),
      ],
    );
  }
}

// STATUS INDICATOR

class _StatusIndicator extends StatelessWidget {
  final Color color;

  const _StatusIndicator({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.25),
            blurRadius: 7,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}
