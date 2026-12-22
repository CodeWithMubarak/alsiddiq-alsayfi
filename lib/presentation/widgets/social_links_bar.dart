import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/services/site_content_service.dart';

/// Launches an external URL safely in a new tab / external app.
Future<void> launchExternalUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// Reusable branded card for Instagram, Facebook, and WhatsApp Product Catalog links.
class SocialFollowCard extends StatelessWidget {
  final bool darkSurface;

  const SocialFollowCard({
    super.key,
    this.darkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SiteContentService.instance,
      builder: (context, _) {
        final content = SiteContentService.instance;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: darkSurface ? const Color(0xFF1A2026) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color:
                  darkSurface ? const Color(0xFF2D3640) : AppColors.borderLight,
            ),
            boxShadow: darkSurface
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.share_rounded,
                    color: AppColors.primaryGreen,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      content.text(
                        'socialCardHeading',
                        'نتشرف بمتابعتكم عبر حساباتنا في مواقع التواصل الاجتماعي',
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: darkSurface ? Colors.white : AppColors.textBlack,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _SocialActionButton(
                    label: content.text('socialInstagramBtn', 'الإنستقرام'),
                    icon: Icons.camera_alt_rounded,
                    backgroundColor: const Color(0xFFE1306C),
                    onPressed: () => launchExternalUrl(
                      content.text('instagramUrl', AppStrings.instagramUrl),
                    ),
                  ),
                  _SocialActionButton(
                    label: content.text('socialFacebookBtn', 'الفيسبوك'),
                    icon: Icons.facebook_rounded,
                    backgroundColor: const Color(0xFF1877F2),
                    onPressed: () => launchExternalUrl(
                      content.text('facebookUrl', AppStrings.facebookUrl),
                    ),
                  ),
                  _SocialActionButton(
                    label: content.text(
                      'socialWhatsappBtn',
                      'للاطلاع على منتجاتنا (كتالوج واتساب)',
                    ),
                    icon: Icons.chat_rounded,
                    backgroundColor: const Color(0xFF25D366),
                    onPressed: () => launchExternalUrl(
                      content.text(
                        'whatsappCatalogUrl',
                        AppStrings.whatsappCatalogUrl,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SocialActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onPressed;

  const _SocialActionButton({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 1,
      ),
    );
  }
}
