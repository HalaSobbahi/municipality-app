
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);
  static const Color greenColor = Color(0xFF26965C);

  int selectedTab = 0;

  bool get isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  // Complaints
  final List<Map<String, dynamic>> complaints = [
    {
      'titleEn': 'Water leakage near the main road',
      'titleAr': 'تسرّب مياه بالقرب من الطريق الرئيسي',
      'date': '18 Dec 2026',
      'categoryEn': 'Water',
      'categoryAr': 'مياه',
      'status': 'In Progress',
      'icon': Icons.water_drop_rounded,
    },
    {
      'titleEn': 'Street light not working',
      'titleAr': 'إنارة الشارع لا تعمل',
      'date': '12 Dec 2026',
      'categoryEn': 'Electricity',
      'categoryAr': 'كهرباء',
      'status': 'Completed',
      'icon': Icons.lightbulb_rounded,
    },
    {
      'titleEn': 'Garbage collection request',
      'titleAr': 'طلب جمع النفايات',
      'date': '08 Dec 2026',
      'categoryEn': 'Garbage',
      'categoryAr': 'نفايات',
      'status': 'Pending',
      'icon': Icons.delete_rounded,
    },
  ];

  // Documents
  final List<Map<String, dynamic>> documents = [
    {
      'titleEn': 'Proof of Residence',
      'titleAr': 'إفادة سكن',
      'subtitleEn': 'Issued document',
      'subtitleAr': 'مستند صادر عن البلدية',
      'icon': Icons.home_work_rounded,
    },
    {
      'titleEn': 'Building Permit',
      'titleAr': 'رخصة بناء',
      'subtitleEn': 'Municipality document',
      'subtitleAr': 'مستند بلدي',
      'icon': Icons.apartment_rounded,
    },
    {
      'titleEn': 'Personal Documents',
      'titleAr': 'المستندات الشخصية',
      'subtitleEn': 'My saved documents',
      'subtitleAr': 'مستنداتي المحفوظة',
      'icon': Icons.folder_rounded,
    },
  ];

  // Invoices
  final List<Map<String, dynamic>> invoices = [
    {
      'titleEn': 'Water Bill',
      'titleAr': 'فاتورة مياه',
      'number': 'INV-2026-001',
      'date': '18 Dec 2026',
      'amount': '\$25.00',
      'status': 'Paid',
      'icon': Icons.water_drop_rounded,
    },
    {
      'titleEn': 'Municipality Fees',
      'titleAr': 'رسوم بلدية',
      'number': 'INV-2026-002',
      'date': '12 Dec 2026',
      'amount': '\$50.00',
      'status': 'Unpaid',
      'icon': Icons.account_balance_rounded,
    },
    {
      'titleEn': 'Service Fees',
      'titleAr': 'رسوم خدمات',
      'number': 'INV-2026-003',
      'date': '08 Dec 2026',
      'amount': '\$15.00',
      'status': 'Paid',
      'icon': Icons.receipt_long_rounded,
    },
  ];

  // Status labels
  String getStatusLabel(String status) {
    if (isArabic) {
      switch (status) {
        case 'Completed':
          return 'مكتملة';
        case 'In Progress':
          return 'قيد المعالجة';
        case 'Pending':
          return 'قيد الانتظار';
        case 'Paid':
          return 'مدفوعة';
        case 'Unpaid':
          return 'غير مدفوعة';
        default:
          return status;
      }
    }
    return status;
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Completed':
      case 'Paid':
        return greenColor;
      case 'In Progress':
        return const Color(0xFFE59A28);
      case 'Unpaid':
        return const Color(0xFFE05A4F);
      default:
        return const Color(0xFF718096);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Profile Header
  Widget buildProfileHeader() {
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person_rounded,
                size: 55,
                color: primaryColor.withValues(alpha: 0.55),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: InkWell(
                onTap: () => showMessage(
                  isArabic
                      ? 'سيتم تفعيل تعديل الصورة قريباً'
                      : 'Profile photo editing will be available soon',
                ),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        const Text(
          'Citizen Name',
          style: TextStyle(
            color: primaryColor,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          isArabic ? 'رقم الهوية: KFD-2026-00124' : 'ID: KFD-2026-00124',
          style: TextStyle(
            color: primaryColor.withValues(alpha: 0.65),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: greenColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_rounded,
                color: greenColor,
                size: 17,
              ),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'مواطن موثّق' : 'Verified Citizen',
                style: const TextStyle(
                  color: greenColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Action Card
  Widget buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.10),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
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
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: primaryColor.withValues(alpha: 0.55),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: primaryColor.withValues(alpha: 0.55),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // Account Settings
  Widget buildAccountSettings() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () => showMessage(
          isArabic
              ? 'سيتم فتح إعدادات الحساب قريباً'
              : 'Account settings will be available soon',
        ),
        icon: const Icon(Icons.settings_outlined, size: 19),
        label: Text(
          isArabic ? 'إعدادات الحساب' : 'Account Settings',
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: const BorderSide(color: primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
      ),
    );
  }

  // Unified Activity Section
  Widget buildActivitySection() {
    final tabs = [
      {
        'en': 'Complaints',
        'ar': 'شكاوي',
        'icon': Icons.report_problem_outlined,
      },
      {
        'en': 'Documents',
        'ar': 'مستنداتي',
        'icon': Icons.folder_open_outlined,
      },
      {
        'en': 'Invoices',
        'ar': 'فواتيري',
        'icon': Icons.receipt_long_outlined,
      },
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Text(
            isArabic ? 'نشاطي' : 'My Activity',
            style: const TextStyle(
              color: primaryColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 17),

          // Categories inside the same box
          Row(
            children: List.generate(tabs.length, (index) {
              final isSelected = selectedTab == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTab = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsetsDirectional.only(end: 6),
                    padding: const EdgeInsets.symmetric(
                      vertical: 11,
                      horizontal: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primaryColor
                          : backgroundColor.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          tabs[index]['icon'] as IconData,
                          size: 19,
                          color: isSelected
                              ? Colors.white
                              : primaryColor,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isArabic
                              ? tabs[index]['ar'] as String
                              : tabs[index]['en'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 18),

          Divider(
            color: primaryColor.withValues(alpha: 0.12),
            height: 1,
          ),

          const SizedBox(height: 17),

          // Selected category content
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: buildTabContent(),
          ),
        ],
      ),
    );
  }

  // Complaint Card
  Widget buildComplaintCard(Map<String, dynamic> complaint) {
    final status = complaint['status'] as String;
    final statusColor = getStatusColor(status);

    return Container(
      key: ValueKey(complaint['titleEn']),
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  complaint['icon'] as IconData,
                  color: primaryColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic
                          ? complaint['titleAr'] as String
                          : complaint['titleEn'] as String,
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${isArabic ? 'التصنيف' : 'Category'}: '
                      '${isArabic ? complaint['categoryAr'] : complaint['categoryEn']}',
                      style: TextStyle(
                        color: primaryColor.withValues(alpha: 0.60),
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      complaint['date'] as String,
                      style: TextStyle(
                        color: primaryColor.withValues(alpha: 0.55),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  getStatusLabel(status),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => showMessage(
                  isArabic
                      ? 'تفاصيل الشكوى قريباً'
                      : 'Complaint details will be available soon',
                ),
                child: Text(
                  isArabic ? 'عرض التفاصيل' : 'View Details',
                  style: const TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Document Card
  Widget buildDocumentCard(Map<String, dynamic> document) {
    return buildSimpleListCard(
      icon: document['icon'] as IconData,
      title: isArabic
          ? document['titleAr'] as String
          : document['titleEn'] as String,
      subtitle: isArabic
          ? document['subtitleAr'] as String
          : document['subtitleEn'] as String,
      onTap: () => showMessage(
        isArabic
            ? 'سيتم فتح المستند قريباً'
            : 'Document details will be available soon',
      ),
    );
  }

  // Invoice Card
  Widget buildInvoiceCard(Map<String, dynamic> invoice) {
    final status = invoice['status'] as String;
    final statusColor = getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  invoice['icon'] as IconData,
                  color: primaryColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic
                          ? invoice['titleAr'] as String
                          : invoice['titleEn'] as String,
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      invoice['number'] as String,
                      style: TextStyle(
                        color: primaryColor.withValues(alpha: 0.55),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                invoice['amount'] as String,
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 12,
                color: primaryColor.withValues(alpha: 0.55),
              ),
              const SizedBox(width: 6),
              Text(
                invoice['date'] as String,
                style: TextStyle(
                  color: primaryColor.withValues(alpha: 0.55),
                  fontSize: 10,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  getStatusLabel(status),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (status == 'Unpaid') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: OutlinedButton(
                onPressed: () => showMessage(
                  isArabic
                      ? 'سيتم تفعيل الدفع قريباً'
                      : 'Payment will be available soon',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: const BorderSide(color: primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: Text(
                  isArabic ? 'ادفع الآن' : 'Pay Now',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Reusable Simple Card
  Widget buildSimpleListCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: primaryColor, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: primaryColor.withValues(alpha: 0.55),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isArabic
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: primaryColor.withValues(alpha: 0.5),
              size: 14,
            ),
          ],
        ),
      ),
    );
  }

  // Tab Content
  Widget buildTabContent() {
    if (selectedTab == 0) {
      return Column(
        key: const ValueKey('complaints'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'شكاواي الأخيرة' : 'Recent Complaints',
            style: const TextStyle(
              color: primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),
          ...complaints.map(buildComplaintCard),
        ],
      );
    }

    if (selectedTab == 1) {
      return Column(
        key: const ValueKey('documents'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'مستنداتي' : 'My Documents',
            style: const TextStyle(
              color: primaryColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),
          ...documents.map(buildDocumentCard),
        ],
      );
    }

    return Column(
      key: const ValueKey('invoices'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isArabic ? 'سجل الفواتير' : 'Invoice History',
          style: const TextStyle(
            color: primaryColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 13),
        ...invoices.map(buildInvoiceCard),
      ],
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
                isArabic ? 'حسابي' : 'My Profile',
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 23),

              Center(child: buildProfileHeader()),

              const SizedBox(height: 22),

              buildAccountSettings(),

              const SizedBox(height: 22),

              buildActionCard(
                icon: Icons.emergency_rounded,
                title: isArabic
                    ? 'جهات الاتصال للطوارئ'
                    : 'Emergency Contacts',
                subtitle: isArabic
                    ? 'أرقام البلدية والخدمات الطارئة'
                    : 'Municipality and emergency service contacts',
                onTap: () => showMessage(
                  isArabic
                      ? 'جهات الاتصال للطوارئ قريباً'
                      : 'Emergency contacts will be available soon',
                ),
              ),

              const SizedBox(height: 11),

              buildActionCard(
                icon: Icons.account_balance_wallet_rounded,
                title: isArabic ? 'إدارة المدفوعات' : 'Manage Payments',
                subtitle: isArabic
                    ? 'إدارة مدفوعاتك وسجل الفواتير'
                    : 'Manage payments and billing history',
                onTap: () {
                  setState(() {
                    selectedTab = 2;
                  });
                },
              ),

              const SizedBox(height: 27),

              buildActivitySection(),
            ],
          ),
        ),
      ),
    );
  }
}
