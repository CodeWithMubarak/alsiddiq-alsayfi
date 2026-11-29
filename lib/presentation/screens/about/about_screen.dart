import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/section_header.dart';

class AboutScreen extends StatelessWidget {
  final Function(String route) onNavigate;

  const AboutScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SectionHeader(
                  tag: 'من نحن',
                  title: 'مصنع الصديق الصيفي للصناعة',
                  subtitle: AppStrings.appSlogan,
                ),
                const SizedBox(height: 48),

                // Factory Brand Card
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(8),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        height: 110,
                        width: 110,
                        child: Image.asset(AppAssets.logo, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'الصديق الصيفي',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textBlack,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'رمز التميز في زمن التعدد',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'منشأة صناعية متطورة متخصصة في هندسة وتصنيع أنظمة التكييف والمكيفات الكبيرة، برادات الماء النقية، الصناديق المجلفنة، واللوحات والصناعات الكهربائية.',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 48),

                // Vision & Mission Cards
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  children: [
                    _buildPillarCard(
                      icon: Icons.visibility_rounded,
                      title: 'رؤيتنا الصناعية',
                      description:
                          'أن نكون الخيار الأول والأكثر موثوقية في المملكة والمنطقة في مجال التكييف والتبريد والصناعات الكهربائية، من خلال تقديم منتجات بمعايير عالمية تناسب البيئة الخليجية.',
                    ),
                    _buildPillarCard(
                      icon: Icons.flag_rounded,
                      title: 'رسالتنا',
                      description:
                          'توفير حلول صناعية مبتكرة تجمع بين الكفاءة العالية والاستدامة وطول العمر الافتراضي، مع الالتزام بأدق معايير الجودة والسلامة وخدمة ما بعد البيع.',
                    ),
                    _buildPillarCard(
                      icon: Icons.verified_user_rounded,
                      title: 'قيمنا',
                      description:
                          'النزاهة في التعامل، الجودة المتناهية في التصنيع، التطوير المستمر، ودعم الصناعة الوطنية ومواكبة رؤية المملكة الصناعية.',
                    ),
                  ],
                ),

                const SizedBox(height: 60),

                // Back to home CTA
                ElevatedButton.icon(
                  onPressed: () => onNavigate('/'),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text(AppStrings.backToHome),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPillarCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryGreenSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryGreen, size: 28),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
