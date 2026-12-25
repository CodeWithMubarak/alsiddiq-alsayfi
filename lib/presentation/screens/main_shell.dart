import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/services/catalog_service.dart';
import '../../data/services/site_content_service.dart';
import '../widgets/custom_footer.dart';
import '../widgets/product_image_view.dart';
import 'home/home_screen.dart';

class MainShell extends StatefulWidget {
  final Widget? child;
  final String currentPath;

  const MainShell({
    super.key,
    this.child,
    this.currentPath = '/',
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  void _navigateTo(String route) {
    if (route == '#categories') {
      if (widget.currentPath != '/') {
        context.go('/');
      }
      Future.delayed(const Duration(milliseconds: 150), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            380.0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
          );
        }
      });
      return;
    }

    context.go(route);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0.0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundWhite,
      endDrawer: _buildAppDrawer(context),
      body: Stack(
        children: [
          // 1. MAIN SCROLLABLE CONTENT (Unified SingleChildScrollView)
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  widget.child ?? HomeScreen(onNavigate: _navigateTo),
                  CustomFooter(onNavigate: _navigateTo),
                ],
              ),
            ),
          ),

          // 2. FLOATING CORNER MENU BUTTON (في الركن لفتح الدراور)
          Positioned(
            top: 20,
            right: 24,
            child: _CornerMenuButton(
              onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
            ),
          ),
        ],
      ),
    );
  }

  // Modern Drawer Housing the full navigation links
  Widget _buildAppDrawer(BuildContext context) {
    return ListenableBuilder(
      listenable: SiteContentService.instance,
      builder: (context, _) {
        final content = SiteContentService.instance;
        final heroLogo = content.media('heroLogo');
        return Drawer(
          backgroundColor: Colors.white,
          child: SafeArea(
            child: Column(
              children: [
                // Drawer Header with Transparent Logo
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 24.0,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        height: 56,
                        width: 56,
                        child: ProductImageView(
                          imageUrl: AppAssets.previewAssetFor(
                            heroLogo.url.isNotEmpty
                                ? heroLogo.url
                                : AppAssets.logo,
                          ),
                          cacheHeight: 160,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              content.text('appTitle', AppStrings.appTitle),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textBlack,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              content.text('appSlogan', AppStrings.appSlogan),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // Navigation Links
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      _buildDrawerTile(
                        icon: Icons.home_rounded,
                        title: content.text('navHome', AppStrings.navHome),
                        route: '/',
                      ),
                      _buildDrawerTile(
                        icon: Icons.grid_view_rounded,
                        title: content.text(
                          'navCategories',
                          AppStrings.navCategories,
                        ),
                        route: '#categories',
                      ),
                      // Categories Sub-items (Live synced & visibility-aware)
                      ListenableBuilder(
                        listenable: CatalogService.instance,
                        builder: (context, _) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 28.0),
                            child: Column(
                              children: CatalogService.instance.visibleCategories
                                  .map((cat) {
                                return ListTile(
                                  dense: true,
                                  title: Text(
                                    cat.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 12,
                                    color: AppColors.primaryGreen,
                                  ),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _navigateTo('/category/${cat.id}');
                                  },
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
                      _buildDrawerTile(
                        icon: Icons.contact_support_outlined,
                        title: content.text(
                          'navContact',
                          AppStrings.navContact,
                        ),
                        route: '/contact',
                      ),
                    ],
                  ),
                ),

                // Drawer Footer Info
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9FAFB),
                    border: Border(
                      top: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.text(
                          'drawerContactHeading',
                          'بيانات التواصل المباشر',
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_rounded,
                            size: 16,
                            color: AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            content.text(
                              'drawerShortPhone',
                              '777416219 - 780461000',
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: AppColors.secondaryBrown,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              content.text(
                                'drawerShortLocation',
                                'حضرموت - تريم (دمون)',
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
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
      },
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required String route,
  }) {
    final bool isActive = widget.currentPath == route;
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.primaryGreen : AppColors.textDark,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
          color: isActive ? AppColors.primaryGreen : AppColors.textBlack,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        _navigateTo(route);
      },
    );
  }
}

/// Floating Corner Menu Button (أيقونة القائمة بالركن)
class _CornerMenuButton extends StatefulWidget {
  final VoidCallback onTap;

  const _CornerMenuButton({required this.onTap});

  @override
  State<_CornerMenuButton> createState() => _CornerMenuButtonState();
}

class _CornerMenuButtonState extends State<_CornerMenuButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _isHovered ? AppColors.primaryGreen : Colors.white.withAlpha(240),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: _isHovered ? AppColors.primaryGreen : AppColors.borderLight,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? AppColors.primaryGreen.withAlpha(60)
                    : Colors.black.withAlpha(18),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.menu_rounded,
                color: _isHovered ? Colors.white : AppColors.primaryGreen,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                SiteContentService.instance.text('menuButtonLabel', 'القائمة'),
                style: TextStyle(
                  color: _isHovered ? Colors.white : AppColors.textBlack,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
