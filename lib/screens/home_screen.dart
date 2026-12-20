
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onReportIssueTap;

  const HomeScreen({
    super.key,
    required this.onReportIssueTap,
  });

  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  // Weather and Prayer Time Cards
  Widget buildInfoCard({
    required String heading,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        height: 115,
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 18,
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
              icon,
              color: primaryColor,
              size: 43,
            ),
          ],
        ),
      ),
    );
  }

  // Water Distribution Card
  Widget buildWaterDistributionCard(bool isArabic) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Color(0xFF9AD9CE),
                  size: 34,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  isArabic ? 'توزيع المياه' : 'Water Distribution',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Current Status
          Container(
            height: 112,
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
                    color: const Color(0xFF087A4B),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(isArabic ? 0 : 16),
                      bottomLeft: Radius.circular(isArabic ? 0 : 16),
                      topRight: Radius.circular(isArabic ? 16 : 0),
                      bottomRight: Radius.circular(isArabic ? 16 : 0),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isArabic ? 'الحالة الحالية' : 'CURRENT STATUS',
                        style: const TextStyle(
                          fontSize: 16,
                          color: primaryColor,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isArabic
                            ? 'نشط: القطاع الشمالي'
                            : 'Active: North Sector',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.only(end: 4),
                  child: ActivePulseIndicator(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tomorrow's Schedule
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: primaryColor,
                size: 27,
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  isArabic
                      ? 'غداً: القطاع الجنوبي (06:00 ص - 02:00 م)'
                      : 'Tomorrow: South Sector (06:00 AM - 02:00 PM)',
                  style: const TextStyle(
                    fontSize: 14,
                    color: primaryColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Quick Action Card
  Widget buildQuickActionCard({
    required BuildContext context,
    required bool isArabic,
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? 'سيتم توفير هذه الخدمة قريباً'
                        : 'This service will be available soon',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
        child: Container(
          height: 115,
          padding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: primaryColor.withValues(alpha: 0.13),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: primaryColor,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Quick Actions Section
  Widget buildQuickActions(BuildContext context, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            isArabic ? 'خدمات سريعة' : 'Quick Actions',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            buildQuickActionCard(
              context: context,
              isArabic: isArabic,
              icon: Icons.report_problem_rounded,
              title: isArabic ? 'تقديم شكوى' : 'Report Issue',
              onTap: onReportIssueTap,
            ),
            const SizedBox(width: 12),
            buildQuickActionCard(
              context: context,
              isArabic: isArabic,
              icon: Icons.receipt_long_rounded,
              title: isArabic ? 'دفع الفواتير' : 'Pay Bills',
            ),
            const SizedBox(width: 12),
            buildQuickActionCard(
              context: context,
              isArabic: isArabic,
              icon: Icons.description_rounded,
              title: isArabic ? 'طلب مستندات' : 'Request Documents',
            ),
          ],
        ),
      ],
    );
  }

  // Section Header with View All
  Widget buildSectionHeader({
    required BuildContext context,
    required bool isArabic,
    required String title,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isArabic
                      ? 'سيتم عرض جميع العناصر قريباً'
                      : 'View all items coming soon',
                ),
              ),
            );
          },
          child: Text(
            isArabic ? 'عرض الكل' : 'View All',
            style: const TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  // Reusable Image Information Card
  Widget buildImageCard({
    required BuildContext context,
    required String image,
    required String title,
    required String description,
    required String category,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(title)),
        );
      },
      child: Container(
        width: 265,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              image,
              height: 125,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 125,
                  color: const Color(0xFFE6F4EE),
                  child: const Center(
                    child: Icon(
                      Icons.image_rounded,
                      size: 45,
                      color: primaryColor,
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF087A4B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Latest News Section
  Widget buildLatestNews(BuildContext context, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionHeader(
          context: context,
          isArabic: isArabic,
          title: isArabic ? 'آخر الأخبار' : 'Latest News',
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 295,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              buildImageCard(
                context: context,
                image: 'assets/images/news_road.jpg',
                category: isArabic ? 'أخبار البلدية' : 'Municipality News',
                title: isArabic
                    ? 'أعمال صيانة الطرقات'
                    : 'Road Maintenance Works',
                description: isArabic
                    ? 'تواصل البلدية جهودها لتحسين الطرقات وتسهيل تنقل المواطنين.'
                    : 'The municipality continues improving local roads and making transportation easier for residents.',
              ),
              const SizedBox(width: 14),
              buildImageCard(
                context: context,
                image: 'assets/images/news_water.jpg',
                category: isArabic ? 'الخدمات العامة' : 'Public Services',
                title: isArabic
                    ? 'تحسين شبكة المياه'
                    : 'Water Network Improvements',
                description: isArabic
                    ? 'متابعة أعمال تطوير شبكة المياه لتحسين الخدمات المقدمة للأهالي.'
                    : 'Updates on water network improvements to provide better services to residents.',
              ),
              const SizedBox(width: 14),
              buildImageCard(
                context: context,
                image: 'assets/images/news_community.jpg',
                category: isArabic ? 'أنشطة محلية' : 'Local Activities',
                title: isArabic
                    ? 'مبادرات لخدمة المجتمع'
                    : 'Community Initiatives',
                description: isArabic
                    ? 'مبادرات محلية لتعزيز التعاون والمشاركة بين أبناء البلدة.'
                    : 'Local initiatives encouraging cooperation and participation among residents.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Upcoming Event Card
  Widget buildEventCard({
    required BuildContext context,
    required bool isArabic,
    required String day,
    required String month,
    required String title,
    required String description,
    required String time,
    required String location,
    required IconData icon,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تفاصيل الفعالية: $title' : 'Event: $title',
            ),
          ),
        );
      },
      child: Container(
        width: 295,
        height: 180,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.05),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Date
            Container(
              width: 62,
              height: 76,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    month,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),

            // Event Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        icon,
                        color: primaryColor,
                        size: 23,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        color: primaryColor,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          time,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: primaryColor,
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Upcoming Events Section
  Widget buildUpcomingEvents(BuildContext context, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionHeader(
          context: context,
          isArabic: isArabic,
          title: isArabic ? 'الفعاليات القادمة' : 'Upcoming Events',
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 190,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              buildEventCard(
                context: context,
                isArabic: isArabic,
                day: '22',
                month: isArabic ? 'كانون الأول' : 'DEC',
                title: isArabic ? 'نشاط بيئي' : 'Environmental Activity',
                description: isArabic
                    ? 'مبادرة لتنظيف وتجميل البلدة.'
                    : 'An initiative to clean and beautify the town.',
                time: isArabic ? '10:00 صباحاً' : '10:00 AM',
                location: isArabic ? 'ساحة البلدة' : 'Town Square',
                icon: Icons.eco_rounded,
              ),
              const SizedBox(width: 14),
              buildEventCard(
                context: context,
                isArabic: isArabic,
                day: '25',
                month: isArabic ? 'كانون الأول' : 'DEC',
                title: isArabic
                    ? 'احتفال مجتمعي'
                    : 'Community Celebration',
                description: isArabic
                    ? 'لقاء ترفيهي لأهالي البلدة.'
                    : 'A social gathering for the community.',
                time: isArabic ? '05:00 مساءً' : '05:00 PM',
                location: isArabic ? 'المركز البلدي' : 'Municipal Center',
                icon: Icons.celebration_rounded,
              ),
              const SizedBox(width: 14),
              buildEventCard(
                context: context,
                isArabic: isArabic,
                day: '28',
                month: isArabic ? 'كانون الأول' : 'DEC',
                title: isArabic ? 'ورشة توعوية' : 'Awareness Workshop',
                description: isArabic
                    ? 'ورشة توعوية لخدمة المجتمع.'
                    : 'An awareness workshop for the community.',
                time: isArabic ? '11:00 صباحاً' : '11:00 AM',
                location: isArabic ? 'المركز الثقافي' : 'Cultural Center',
                icon: Icons.groups_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Village Gallery Image Card - Image Only
  Widget buildVillageImageCard({
    required BuildContext context,
    required String image,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenImagePage(
              imagePath: image,
            ),
          ),
        );
      },
      child: Container(
        width: 235,
        height: 175,
        margin: const EdgeInsetsDirectional.only(end: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          image,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: backgroundColor,
              child: const Center(
                child: Icon(
                  Icons.image_rounded,
                  size: 45,
                  color: primaryColor,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Village Gallery Section
  Widget buildVillageGallery(BuildContext context, bool isArabic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionHeader(
          context: context,
          isArabic: isArabic,
          title: isArabic ? 'صور من البلدة' : 'Village Gallery',
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 175,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              buildVillageImageCard(
                context: context,
                image: 'assets/images/1.jpeg',
              ),
              buildVillageImageCard(
                context: context,
                image: 'assets/images/2.jpeg',
              ),
              buildVillageImageCard(
                context: context,
                image: 'assets/images/3.jpeg',
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Infrastructure & Community Section
  Widget buildInfrastructureSection(
    BuildContext context,
    bool isArabic,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Your Infrastructure & Community content can go here.
      ],
    );
  }

  // Main Screen
  @override
  Widget build(BuildContext context) {
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 25,
          ),
          child: Column(
            children: [
              // Municipality Logo + Notification Icon
              SizedBox(
                height: 110,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 110,
                      height: 110,
                      fit: BoxFit.contain,
                    ),

                    // Notification Bell
                    Positioned(
                      top: 30,
                      right: isArabic ? null : 0,
                      left: isArabic ? 0 : null,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: primaryColor.withValues(alpha: 0.12),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryColor.withValues(alpha: 0.07),
                                  blurRadius: 7,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.notifications_rounded,
                              color: primaryColor,
                              size: 23,
                            ),
                          ),
                          Positioned(
                            top: -5,
                            right: isArabic ? null : -5,
                            left: isArabic ? -5 : null,
                            child: Container(
                              width: 17,
                              height: 17,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '3',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Weather and Prayer Time Cards
              Row(
                children: [
                  buildInfoCard(
                    heading: isArabic ? 'كفردينس' : 'Kafardines',
                    value: '24°C',
                    icon: Icons.cloud_queue_rounded,
                  ),
                  const SizedBox(width: 12),
                  buildInfoCard(
                    heading: isArabic ? 'التالي: العصر' : 'Next: Asr',
                    value: '15:42',
                    icon: Icons.mosque_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 25),

              // Water Distribution
              buildWaterDistributionCard(isArabic),
              const SizedBox(height: 28),

              // Quick Actions
              buildQuickActions(context, isArabic),
              const SizedBox(height: 28),

              // Latest News
              buildLatestNews(context, isArabic),
              const SizedBox(height: 28),

              // Upcoming Events
              buildUpcomingEvents(context, isArabic),
              const SizedBox(height: 28),

              // Village Gallery
              buildVillageGallery(context, isArabic),
              const SizedBox(height: 28),

              // Infrastructure & Community
              buildInfrastructureSection(context, isArabic),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// Full Screen Image Page
class FullScreenImagePage extends StatelessWidget {
  final String imagePath;

  const FullScreenImagePage({
    super.key,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SizedBox.expand(
        child: Center(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Image.asset(
              imagePath,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

// Animated Active Status Indicator
class ActivePulseIndicator extends StatefulWidget {
  const ActivePulseIndicator({super.key});

  @override
  State<ActivePulseIndicator> createState() =>
      _ActivePulseIndicatorState();
}

class _ActivePulseIndicatorState extends State<ActivePulseIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.6,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _opacityAnimation = Tween<double>(
      begin: 0.35,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF087A4B).withValues(
                      alpha: _opacityAnimation.value,
                    ),
                  ),
                ),
              ),
              Container(
                width: 13,
                height: 13,
                decoration: const BoxDecoration(
                  color: Color(0xFF087A4B),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
