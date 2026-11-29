import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/services/catalog_service.dart';
import '../widgets/custom_footer.dart';
import 'about/about_screen.dart';
import 'admin/admin_dashboard_screen.dart';
import 'category/category_screen.dart';
import 'contact/contact_screen.dart';
import 'home/home_screen.dart';
import 'product_details/product_details_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();

  String _currentRoute = '/';
  String? _activeCategoryId;
  String? _activeProductId;

  void _navigateTo(String route) {
    setState(() {
      if (route == '#categories') {
        _currentRoute = '/';
        _activeCategoryId = null;
        _activeProductId = null;
        // Smooth scroll down to categories section
        Future.delayed(const Duration(milliseconds: 100), () {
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

      if (route.startsWith('/category/')) {
        _activeCategoryId = route.replaceFirst('/category/', '');
        _currentRoute = '/category';
        _activeProductId = null;
      } else if (route.startsWith('/product/')) {
        _activeProductId = route.replaceFirst('/product/', '');
        _currentRoute = '/product';
      } else {
        _currentRoute = route;
        _activeCategoryId = null;
        _activeProductId = null;
      }

      // Scroll to top on new route
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0.0);
      }
    });
  }

  Widget _buildBody() {
    switch (_currentRoute) {
      case '/':
        return HomeScreen(
          onNavigate: _navigateTo,
          scrollController: _scrollController,
        );
      case '/category':
        return CategoryScreen(
          categoryId: _activeCategoryId ?? 'air_conditioners',
          onNavigate: _navigateTo,
        );
      case '/product':
        return ProductDetailsScreen(
          productId: _activeProductId ?? 'ac_01',
          onNavigate: _navigateTo,
        );
      case '/about':
        return AboutScreen(onNavigate: _navigateTo);
      case '/contact':
        return ContactScreen(onNavigate: _navigateTo);
      case '/admin':
        return AdminDashboardScreen(onNavigate: _navigateTo);
      default:
        return HomeScreen(
          onNavigate: _navigateTo,
          scrollController: _scrollController,
        );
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
      // No top bar here! Put in the corner in drawer as requested by user
      endDrawer: _buildAppDrawer(context),
      body: Stack(
        children: [
          // 1. MAIN SCROLLABLE CONTENT
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _currentRoute == '/' ? null : _scrollController,
              child: Column(
                children: [
                  _buildBody(),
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
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header with Transparent Logo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: Row(
                children: [
                  SizedBox(
                    height: 56,
                    width: 56,
                    child: Image.asset(AppAssets.logo, fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          AppStrings.appTitle,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textBlack,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          AppStrings.appSlogan,
                          style: TextStyle(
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
                    title: AppStrings.navHome,
                    route: '/',
                  ),
                  _buildDrawerTile(
                    icon: Icons.grid_view_rounded,
                    title: AppStrings.navCategories,
                    route: '#categories',
                  ),
                  // Categories Sub-items
                  Padding(
                    padding: const EdgeInsets.only(right: 28.0),
                    child: Column(
                      children: CatalogService.instance.categories.map((cat) {
                        return ListTile(
                          dense: true,
                          title: Text(
                            cat.title,
                            style: const TextStyle(fontSize: 13, color: AppColors.textDark),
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
                  ),
                  _buildDrawerTile(
                    icon: Icons.info_outline_rounded,
                    title: AppStrings.navAbout,
                    route: '/about',
                  ),
                  _buildDrawerTile(
                    icon: Icons.contact_support_outlined,
                    title: AppStrings.navContact,
                    route: '/contact',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Divider(color: AppColors.borderLight),
                  ),
                  _buildDrawerTile(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'لوحة تحكم المدير',
                    route: '/admin',
                  ),
                ],
              ),
            ),

            // Drawer Footer Info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'بيانات التواصل المباشر',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textBlack,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone_rounded, size: 16, color: AppColors.primaryGreen),
                      SizedBox(width: 8),
                      Text('+966 50 000 0000', style: TextStyle(fontSize: 13, color: AppColors.textDark)),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 16, color: AppColors.secondaryBrown),
                      SizedBox(width: 8),
                      Text('المملكة العربية السعودية', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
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

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required String route,
  }) {
    final bool isActive = _currentRoute == route;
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
                'القائمة',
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
