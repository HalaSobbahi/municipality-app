
import 'package:flutter/material.dart';

class ServicesScreen extends StatefulWidget {
  final VoidCallback onReportIssueTap;

  const ServicesScreen({
    super.key,
    required this.onReportIssueTap,
  });

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  final TextEditingController _searchController =
      TextEditingController();

  String searchQuery = '';

  bool get isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Main service categories
  List<Map<String, dynamic>> get categories => [
        {
          'title': isArabic ? 'المستندات الرسمية' : 'Official Documents',
          'subtitle': isArabic
              ? 'اطلب المستندات والشهادات الرسمية'
              : 'Request official documents and certificates',
          'icon': Icons.description_rounded,
        },
        {
          'title': isArabic ? 'الفواتير والمدفوعات' : 'Bills & Payments',
          'subtitle': isArabic
              ? 'إدارة الفواتير والرسوم البلدية'
              : 'Manage bills and municipal fees',
          'icon': Icons.account_balance_wallet_rounded,
        },
        {
          'title': isArabic ? 'الخدمات المجتمعية' : 'Community Services',
          'subtitle': isArabic
              ? 'خدمات ومبادرات لخدمة المجتمع'
              : 'Services and initiatives for residents',
          'icon': Icons.people_alt_rounded,
        },
        {
          'title': isArabic ? 'دليل البلدة' : 'Village Directory',
          'subtitle': isArabic
              ? 'اكتشف الأماكن والخدمات المحلية'
              : 'Explore local places and services',
          'icon': Icons.location_city_rounded,
        },
        {
          'title': isArabic ? 'وظائف وتطوع' : 'Jobs & Volunteers',
          'subtitle': isArabic
              ? 'اكتشف فرص العمل والتطوع'
              : 'Discover jobs and volunteering opportunities',
          'icon': Icons.work_rounded,
        },
      ];

  // Popular services
  List<Map<String, dynamic>> get popularServices => [
        {
          'title': isArabic ? 'طلب إفادة سكن' : 'Request Residence Certificate',
          'category': isArabic ? 'المستندات الرسمية' : 'Official Documents',
          'icon': Icons.home_work_rounded,
        },
        {
          'title': isArabic ? 'دفع الرسوم البلدية' : 'Pay Municipal Fees',
          'category': isArabic ? 'الفواتير والمدفوعات' : 'Bills & Payments',
          'icon': Icons.receipt_long_rounded,
        },
        {
          'title': isArabic ? 'تقديم شكوى' : 'Report an Issue',
          'category': isArabic ? 'الخدمات المجتمعية' : 'Community Services',
          'icon': Icons.report_problem_rounded,
        },
        {
          'title': isArabic ? 'طلب مستند رسمي' : 'Request Official Document',
          'category': isArabic ? 'المستندات الرسمية' : 'Official Documents',
          'icon': Icons.file_present_rounded,
        },
        {
          'title': isArabic ? 'فرص التطوع' : 'Volunteer Opportunities',
          'category': isArabic ? 'وظائف وتطوع' : 'Jobs & Volunteers',
          'icon': Icons.volunteer_activism_rounded,
        },
      ];

  // Open selected service
  void openService(String title) {
    if (title == 'Report an Issue' || title == 'تقديم شكوى') {
      widget.onReportIssueTap();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'سيتم توفير $title قريباً'
              : '$title will be available soon',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Search Bar
  Widget buildSearchBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value.trim().toLowerCase();
          });
        },
        style: const TextStyle(
          color: primaryColor,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: isArabic
              ? 'ابحث عن خدمة...'
              : 'Search for a service...',
          hintStyle: TextStyle(
            color: primaryColor.withValues(alpha: 0.45),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: primaryColor,
            size: 25,
          ),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      searchQuery = '';
                    });
                  },
                  icon: const Icon(
                    Icons.close_rounded,
                    color: primaryColor,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 17,
          ),
        ),
      ),
    );
  }

  // Section Title
  Widget buildSectionTitle(String title) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
    );
  }

  // Main Category Card
  Widget buildCategoryCard({
    required String title,
    required String subtitle,
    required IconData icon,
    bool fullWidth = false,
  }) {
    return InkWell(
      onTap: () => openService(title),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: fullWidth ? double.infinity : null,
        height: fullWidth ? 110 : 155,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.12),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.045),
              blurRadius: 9,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: fullWidth
            ? Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      icon,
                      color: primaryColor,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: primaryColor.withValues(alpha: 0.65),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: primaryColor,
                    size: 16,
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      icon,
                      color: primaryColor,
                      size: 27,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primaryColor.withValues(alpha: 0.65),
                          fontSize: 10,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  // Popular Service Item
  Widget buildPopularService({
    required String title,
    required String category,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () => openService(title),
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 23,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category,
                    style: TextStyle(
                      color: primaryColor.withValues(alpha: 0.55),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: primaryColor,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories = categories.where((item) {
      return item['title'].toString().toLowerCase().contains(searchQuery) ||
          item['subtitle'].toString().toLowerCase().contains(searchQuery);
    }).toList();

    final filteredPopular = popularServices.where((item) {
      return item['title'].toString().toLowerCase().contains(searchQuery) ||
          item['category'].toString().toLowerCase().contains(searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Header
              Text(
                isArabic ? 'الخدمات' : 'Services',
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                isArabic
                    ? 'اكتشف الخدمات التي تقدمها بلدية كفردينس'
                    : 'Explore the services offered by Kafardines Municipality.',
                style: TextStyle(
                  color: primaryColor.withValues(alpha: 0.65),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 23),

              // Search
              buildSearchBar(),

              const SizedBox(height: 28),

              // Main Categories
              buildSectionTitle(
                isArabic ? 'تصفح الخدمات' : 'Explore Services',
              ),

              const SizedBox(height: 15),

              // First two categories
              Row(
                children: [
                  Expanded(
                    child: filteredCategories.any(
                            (e) => e['title'] == categories[0]['title'])
                        ? buildCategoryCard(
                            title: categories[0]['title'],
                            subtitle: categories[0]['subtitle'],
                            icon: categories[0]['icon'],
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: filteredCategories.any(
                            (e) => e['title'] == categories[1]['title'])
                        ? buildCategoryCard(
                            title: categories[1]['title'],
                            subtitle: categories[1]['subtitle'],
                            icon: categories[1]['icon'],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Community Services
              if (filteredCategories.any(
                  (e) => e['title'] == categories[2]['title']))
                buildCategoryCard(
                  title: categories[2]['title'],
                  subtitle: categories[2]['subtitle'],
                  icon: categories[2]['icon'],
                  fullWidth: true,
                ),

              const SizedBox(height: 12),

              // Village Directory and Jobs
              Row(
                children: [
                  Expanded(
                    child: filteredCategories.any(
                            (e) => e['title'] == categories[3]['title'])
                        ? buildCategoryCard(
                            title: categories[3]['title'],
                            subtitle: categories[3]['subtitle'],
                            icon: categories[3]['icon'],
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: filteredCategories.any(
                            (e) => e['title'] == categories[4]['title'])
                        ? buildCategoryCard(
                            title: categories[4]['title'],
                            subtitle: categories[4]['subtitle'],
                            icon: categories[4]['icon'],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Popular Services
              buildSectionTitle(
                isArabic ? 'الخدمات الأكثر استخداماً' : 'Popular Services',
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.04),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: filteredPopular.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            isArabic
                                ? 'لا توجد خدمات مطابقة'
                                : 'No matching services found',
                            style: const TextStyle(
                              color: primaryColor,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (int i = 0; i < filteredPopular.length; i++) ...[
                            buildPopularService(
                              title: filteredPopular[i]['title'],
                              category: filteredPopular[i]['category'],
                              icon: filteredPopular[i]['icon'],
                            ),
                            if (i != filteredPopular.length - 1)
                              Divider(
                                height: 1,
                                color: primaryColor.withValues(alpha: 0.10),
                              ),
                          ],
                        ],
                      ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }
}
