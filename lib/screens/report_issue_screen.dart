
import 'package:flutter/material.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() =>
      _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  static const Color primaryColor = Color(0xFF014A46);
  static const Color backgroundColor = Color(0xFFE6F4EE);

  final TextEditingController _descriptionController =
      TextEditingController();

  String? selectedCategory;
  bool includeLocation = false;

  // Temporary photo selection state.
  // Connect this to an image picker later.
  bool hasPhoto = false;

  bool get isArabic =>
      Localizations.localeOf(context).languageCode == 'ar';

  List<Map<String, dynamic>> get categories => [
        {
          'value': 'Water Leak',
          'label': isArabic ? 'تسرّب مياه' : 'Water Leak',
          'icon': Icons.water_drop_rounded,
        },
        {
          'value': 'Garbage',
          'label': isArabic ? 'نفايات' : 'Garbage',
          'icon': Icons.delete_rounded,
        },
        {
          'value': 'Roads',
          'label': isArabic ? 'الطرقات' : 'Roads',
          'icon': Icons.add_road_rounded,
        },
        {
          'value': 'Other',
          'label': isArabic ? 'أخرى' : 'Other',
          'icon': Icons.more_horiz_rounded,
        },
      ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  // Submit complaint validation
  void submitReport() {
    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يرجى اختيار فئة الشكوى'
                : 'Please select an issue category',
          ),
        ),
      );
      return;
    }

    if (!hasPhoto) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يرجى إضافة صورة للمشكلة'
                : 'Please add a photo of the issue',
          ),
        ),
      );
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'يرجى كتابة تفاصيل الشكوى'
                : 'Please describe the issue',
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تم تجهيز شكواك بنجاح'
              : 'Your complaint has been prepared successfully',
        ),
        backgroundColor: primaryColor,
      ),
    );
  }

  // Section heading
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

  // Category selection
  Widget buildCategorySelection() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 11,
        crossAxisSpacing: 11,
        childAspectRatio: 3.1,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final isSelected = selectedCategory == category['value'];

        return InkWell(
          onTap: () {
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
                      color: isSelected ? Colors.white : primaryColor,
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

  // Photo upload section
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
          Icon(
            hasPhoto
                ? Icons.check_circle_rounded
                : Icons.cloud_upload_outlined,
            size: 35,
            color: primaryColor.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 9),
          Text(
            isArabic
                ? 'أضف صورة للمشكلة'
                : 'Add a photo of the issue',
            style: const TextStyle(
              color: primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isArabic
                ? 'الصورة مطلوبة لمراجعة الشكوى'
                : 'A photo is required to review your complaint',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primaryColor.withValues(alpha: 0.55),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              // Temporary placeholder until image picker is connected.
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? 'سيتم تفعيل اختيار الصور قريباً'
                        : 'Photo selection will be connected soon',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add_a_photo_rounded, size: 18),
            label: Text(isArabic ? 'إضافة صورة' : 'Add Photo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: const BorderSide(color: primaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          if (hasPhoto) ...[
            const SizedBox(height: 8),
            Text(
              isArabic ? 'تمت إضافة الصورة' : 'Photo added',
              style: const TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Optional location section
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
                onChanged: (value) {
                  setState(() {
                    includeLocation = value;
                  });
                },
              ),
            ],
          ),
          if (includeLocation) ...[
            const SizedBox(height: 10),
            Container(
              height: 155,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFDCEAE3),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 25,
                    left: 25,
                    child: Container(
                      width: 100,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 35,
                    right: 15,
                    child: Container(
                      width: 130,
                      height: 9,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 35,
                    child: Icon(
                      Icons.park_rounded,
                      color: primaryColor.withValues(alpha: 0.2),
                      size: 30,
                    ),
                  ),
                  const Icon(
                    Icons.location_on_rounded,
                    color: primaryColor,
                    size: 42,
                  ),
                  Positioned(
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isArabic
                            ? 'اضغط لتحديد الموقع'
                            : 'Tap to select location',
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isArabic
                            ? 'سيتم تفعيل تحديد الموقع على الخريطة قريباً'
                            : 'Map location selection will be available soon',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(
                  isArabic ? 'اختيار الموقع على الخريطة' : 'Choose on Map',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: BorderSide(
                    color: primaryColor.withValues(alpha: 0.3),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.only(left: 30, bottom: 4),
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

  // Description field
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

  // What happens next section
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
                  isArabic ? 'ماذا يحدث بعد ذلك؟' : 'What happens next?',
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
              // Page title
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

              // 1. Category - Required
              buildSectionTitle(
                isArabic ? '1. فئة المشكلة *' : '1. Issue Category *',
                subtitle: isArabic
                    ? 'اختر الفئة التي تصف المشكلة'
                    : 'Select the category that best describes the issue',
              ),

              const SizedBox(height: 13),

              buildCategorySelection(),

              const SizedBox(height: 25),

              // 2. Photos - Required
              buildSectionTitle(
                isArabic ? '2. إضافة صورة *' : '2. Upload Photo *',
                subtitle: isArabic
                    ? 'أضف صورة توضح المشكلة'
                    : 'Attach a photo showing the issue',
              ),

              const SizedBox(height: 13),

              buildPhotoSection(),

              const SizedBox(height: 25),

              // 3. Location - Optional
              buildSectionTitle(
                isArabic ? '3. موقع المشكلة' : '3. Issue Location',
                subtitle: isArabic
                    ? 'اختياري - يمكنك تحديد موقع المشكلة على الخريطة'
                    : 'Optional - You can mark the issue on the map',
              ),

              const SizedBox(height: 13),

              buildLocationSection(),

              const SizedBox(height: 25),

              // 4. Description - Required
              buildSectionTitle(
                isArabic ? '4. تفاصيل الشكوى *' : '4. Complaint Details *',
                subtitle: isArabic
                    ? 'أخبرنا بما حدث'
                    : 'Tell us what happened',
              ),

              const SizedBox(height: 13),

              buildDescriptionField(),

              const SizedBox(height: 25),

              buildNextStepsCard(),

              const SizedBox(height: 25),

              // Submit button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.send_rounded,
                        size: 19,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isArabic ? 'إرسال الشكوى' : 'Submit Complaint',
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
