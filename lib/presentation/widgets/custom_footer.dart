import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/services/catalog_service.dart';
import 'responsive_layout.dart';
import 'social_links_bar.dart';

class CustomFooter extends StatelessWidget {
  final Function(String route) onNavigate;

  const CustomFooter({
    super.key,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Container(
      color: const Color(0xFF13171B),
      child: Column(
        children: [
          // Top gradient bar
          Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradientHorizontal,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 64.0 : 24.0,
              vertical: 48.0,
            ),
            child: Column(
              children: [
                Wrap(
                  spacing: 40,
                  runSpacing: 36,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    // Col 1: Brand & Slogan
                    SizedBox(
                      width: isDesktop ? 340 : double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                height: 48,
                                width: 48,
                                child: Image.asset(
                                  AppAssets.logo,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                    Icons.eco_rounded,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.appTitle,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      AppStrings.appSlogan,
                                      style: const TextStyle(
                                        color: AppColors.primaryGreenLight,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            AppStrings.brandSubtitle,
                            style: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 13,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _buildSocialIcon(
                                Icons.camera_alt_rounded,
                                tooltip: 'الإنستقرام',
                                onTap: () =>
                                    launchExternalUrl(AppStrings.instagramUrl),
                              ),
                              _buildSocialIcon(
                                Icons.facebook_rounded,
                                tooltip: 'الفيسبوك',
                                onTap: () =>
                                    launchExternalUrl(AppStrings.facebookUrl),
                              ),
                              _buildSocialIcon(
                                Icons.chat_rounded,
                                tooltip: 'كتالوج منتجاتنا (واتساب)',
                                onTap: () => launchExternalUrl(
                                    AppStrings.whatsappCatalogUrl),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Col 2: Categories Links (Live synced)
                    SizedBox(
                      width: isDesktop ? 220 : 160,
                      child: ListenableBuilder(
                        listenable: CatalogService.instance,
                        builder: (context, _) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'أقسام المنتجات',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 14),
                              ...CatalogService.instance.categories.map(
                                (cat) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InkWell(
                                    onTap: () => onNavigate('/category/${cat.id}'),
                                    child: Text(
                                      cat.title,
                                      style: const TextStyle(
                                        color: Color(0xFFD1D5DB),
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    // Col 3: Quick Navigation
                    SizedBox(
                      width: isDesktop ? 180 : 140,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'روابط سريعة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildFooterLink('الرئيسية', () => onNavigate('/')),
                          _buildFooterLink(
                              'من نحن', () => onNavigate('/about')),
                          _buildFooterLink(
                              'تواصل معنا', () => onNavigate('/contact')),
                          _buildFooterLink(
                              'أقسام المنتجات', () => onNavigate('#categories')),
                        ],
                      ),
                    ),

                    // Col 4: Contact & Location
                    SizedBox(
                      width: isDesktop ? 280 : double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'بيانات التواصل بالمصنع',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildContactRow(
                            Icons.location_on_rounded,
                            AppStrings.factoryLocation,
                          ),
                          const SizedBox(height: 10),
                          _buildContactRow(
                            Icons.phone_rounded,
                            AppStrings.factoryPhone,
                          ),
                          const SizedBox(height: 10),
                          _buildContactRow(
                            Icons.email_rounded,
                            AppStrings.factoryEmail,
                          ),
                          const SizedBox(height: 10),
                          _buildContactRow(
                            Icons.access_time_rounded,
                            AppStrings.workingHours,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 48),
                const Divider(color: Color(0xFF262C33)),
                const SizedBox(height: 24),

                // Copyright
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'جميع الحقوق محفوظة © الصديق الصيفي',
                      style: TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      AppStrings.appSlogan,
                      style: const TextStyle(
                        color: AppColors.primaryGreenLight,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(
    IconData icon, {
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF20262C),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  Widget _buildFooterLink(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFD1D5DB),
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }

  Widget _buildContactRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.secondaryBrownLight, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
