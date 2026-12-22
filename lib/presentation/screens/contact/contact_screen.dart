import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/site_content_service.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/section_header.dart';
import '../../widgets/social_links_bar.dart';

class ContactScreen extends StatefulWidget {
  final Function(String route) onNavigate;

  const ContactScreen({super.key, required this.onNavigate});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedCategory = 'المكيفات';

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        SiteContentService.instance,
        CatalogService.instance,
      ]),
      builder: (context, _) {
        final content = SiteContentService.instance;
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 64.0 : 20.0,
              vertical: 50.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    SectionHeader(
                      tag: content.text('contactHeaderTag', 'تواصل معنا'),
                      title: content.text(
                        'contactHeaderTitle',
                        'نسعد بخدمتكم وتلبية استفساراتكم',
                      ),
                      subtitle: content.text(
                        'contactHeaderSubtitle',
                        'تواصل مباشرة مع إدارة المبيعات والمشاريع بمصنع الصديق الصيفي لطلب عروض الأسعار والكتالوجات الفنية.',
                      ),
                    ),
                    const SizedBox(height: 48),

                    isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildContactInfoCard(content),
                              ),
                              const SizedBox(width: 40),
                              Expanded(
                                flex: 6,
                                child: _buildContactForm(context, content),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              _buildContactInfoCard(content),
                              const SizedBox(height: 36),
                              _buildContactForm(context, content),
                            ],
                          ),
                    const SizedBox(height: 36),
                    const SocialFollowCard(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContactInfoCard(SiteContentService content) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: AppColors.greenGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGreen.withAlpha(50),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            content.text('contactCardTitle', 'بيانات الاتصال والمصنع'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content.text(
              'contactCardSubtitle',
              'يسعدنا استقبال اتصالاتكم وزيارتكم لمقر المصنع خلال أوقات الدوام الرسمي.',
            ),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          _buildInfoItem(
            Icons.location_on_rounded,
            'الموقع والمقر',
            content.text('factoryLocation', AppStrings.factoryLocation),
          ),
          const SizedBox(height: 20),
          _buildInfoItem(
            Icons.phone_in_talk_rounded,
            'الهاتف والمبيعات',
            content.text('factoryPhone', AppStrings.factoryPhone),
          ),
          const SizedBox(height: 20),
          _buildInfoItem(
            Icons.email_rounded,
            'البريد الإلكتروني',
            content.text('factoryEmail', AppStrings.factoryEmail),
          ),
          const SizedBox(height: 20),
          _buildInfoItem(
            Icons.access_time_filled_rounded,
            'أوقات العمل',
            content.text('workingHours', AppStrings.workingHours),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    content.text(
                      'contactVerifiedNote',
                      'جاهزون لتوريد المشاريع الحكومية والخاصة والمنشآت الصناعية.',
                    ),
                    style: const TextStyle(color: Colors.white, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String val) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                val,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactForm(BuildContext context, SiteContentService content) {
    final categoryTitles = [
      for (final c in CatalogService.instance.visibleCategories) c.title,
      'استفسار عام / أخرى',
    ];
    final effectiveSelected = categoryTitles.contains(_selectedCategory)
        ? _selectedCategory
        : categoryTitles.first;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 15,
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content.text('contactFormTitle', 'أرسل رسالتك واستفسارك'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل أو اسم الجهة / الشركة',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'رقم الجوال للتواصل',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: effectiveSelected,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'القسم أو المنتج المطلوب',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categoryTitles
                  .map(
                    (title) => DropdownMenuItem(
                      value: title,
                      child: Text(title),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedCategory = val);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'تفاصيل الطلب أو المواصفات المطلوبة',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        content.text(
                          'contactSuccessToast',
                          'شكراً لتواصلك! تم استلام طلبك وسيتواصل معك فريق مصنع الصديق الصيفي قريباً.',
                        ),
                      ),
                      backgroundColor: AppColors.primaryGreen,
                    ),
                  );
                },
                icon: const Icon(Icons.send_rounded),
                label: Text(
                  content.text('contactSubmitBtn', 'إرسال الطلب الآن'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
