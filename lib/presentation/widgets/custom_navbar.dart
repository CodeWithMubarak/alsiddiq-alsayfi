import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import 'responsive_layout.dart';

class CustomNavbar extends StatelessWidget implements PreferredSizeWidget {
  final String activeRoute;
  final Function(String route) onNavigate;
  final VoidCallback? onOpenDrawer;

  const CustomNavbar({
    super.key,
    required this.activeRoute,
    required this.onNavigate,
    this.onOpenDrawer,
  });

  @override
  Size get preferredSize => const Size.fromHeight(84);

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        border: const Border(
          bottom: BorderSide(color: AppColors.borderLight, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 48.0 : 20.0,
            vertical: 10,
          ),
          child: Row(
            children: [
              // Factory Brand Logo & Identity
              InkWell(
                onTap: () => onNavigate('/'),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    SizedBox(
                      height: 52,
                      width: 52,
                      child: Image.asset(
                        AppAssets.logo,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                          Icons.eco_rounded,
                          color: AppColors.primaryGreen,
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.appTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textBlack,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.appSlogan,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Desktop Navigation Links
              if (isDesktop) ...[
                _buildNavItem(AppStrings.navHome, '/', activeRoute == '/'),
                const SizedBox(width: 28),
                _buildNavItem(
                  AppStrings.navCategories,
                  '#categories',
                  activeRoute.contains('category') || activeRoute == '#categories',
                ),
                const SizedBox(width: 28),
                _buildNavItem(
                  AppStrings.navAbout,
                  '/about',
                  activeRoute == '/about',
                ),
                const SizedBox(width: 28),
                _buildNavItem(
                  AppStrings.navContact,
                  '/contact',
                  activeRoute == '/contact',
                ),
                const SizedBox(width: 32),
                ElevatedButton.icon(
                  onPressed: () => onNavigate('/contact'),
                  icon: const Icon(Icons.request_quote_rounded, size: 18),
                  label: const Text('طلب تسعيرة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ] else ...[
                // Mobile Drawer Toggle Button
                IconButton(
                  onPressed: onOpenDrawer,
                  icon: const Icon(
                    Icons.menu_rounded,
                    color: AppColors.textBlack,
                    size: 28,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(String title, String route, bool isActive) {
    return InkWell(
      onTap: () => onNavigate(route),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive
                    ? AppColors.primaryGreen
                    : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2.5,
              width: isActive ? 24 : 0,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
