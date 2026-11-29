import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/about/about_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/category/category_screen.dart';
import '../screens/contact/contact_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/main_shell.dart';
import '../screens/product_details/product_details_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainShell(
          currentPath: state.uri.path,
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => HomeScreen(
            onNavigate: (route) => _handleNavigate(context, route),
          ),
        ),
        GoRoute(
          path: '/category/:id',
          builder: (context, state) {
            final categoryId =
                state.pathParameters['id'] ?? 'air_conditioners';
            return CategoryScreen(
              categoryId: categoryId,
              onNavigate: (route) => _handleNavigate(context, route),
            );
          },
        ),
        GoRoute(
          path: '/product/:id',
          builder: (context, state) {
            final productId = state.pathParameters['id'] ?? 'ac_01';
            return ProductDetailsScreen(
              productId: productId,
              onNavigate: (route) => _handleNavigate(context, route),
            );
          },
        ),
        GoRoute(
          path: '/about',
          builder: (context, state) => AboutScreen(
            onNavigate: (route) => _handleNavigate(context, route),
          ),
        ),
        GoRoute(
          path: '/contact',
          builder: (context, state) => ContactScreen(
            onNavigate: (route) => _handleNavigate(context, route),
          ),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => AdminDashboardScreen(
            onNavigate: (route) => _handleNavigate(context, route),
          ),
        ),
      ],
    ),
  ],
);

void _handleNavigate(BuildContext context, String route) {
  if (route == '#categories') {
    if (GoRouterState.of(context).uri.path != '/') {
      context.go('/');
    }
    return;
  }
  context.go(route);
}
