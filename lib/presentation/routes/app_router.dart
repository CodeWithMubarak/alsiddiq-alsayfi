import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../screens/category/category_screen.dart' deferred as category_lib;
import '../screens/contact/contact_screen.dart' deferred as contact_lib;
import '../screens/home/home_screen.dart';
import '../screens/main_shell.dart';
import '../screens/product_details/product_details_screen.dart'
    deferred as product_lib;

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

final Set<String> _loadedRouteLibraries = <String>{};
final Map<String, Future<void>> _inFlightRouteLibraries =
    <String, Future<void>>{};

Future<void> _loadRouteLibrary(
  String key,
  Future<void> Function() loader,
) {
  if (_loadedRouteLibraries.contains(key)) {
    return Future<void>.value();
  }
  return _inFlightRouteLibraries.putIfAbsent(key, () async {
    await loader();
    _loadedRouteLibraries.add(key);
    _inFlightRouteLibraries.remove(key);
  });
}

class _DeferredRouteView extends StatefulWidget {
  final String libraryKey;
  final Future<void> Function() loader;
  final WidgetBuilder builder;

  const _DeferredRouteView({
    super.key,
    required this.libraryKey,
    required this.loader,
    required this.builder,
  });

  @override
  State<_DeferredRouteView> createState() => _DeferredRouteViewState();
}

class _DeferredRouteViewState extends State<_DeferredRouteView> {
  late bool _ready;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _ready = _loadedRouteLibraries.contains(widget.libraryKey);
    if (!_ready) {
      _startLoad();
    }
  }

  void _startLoad() {
    _loadRouteLibrary(widget.libraryKey, widget.loader).then((_) {
      if (mounted) {
        setState(() {
          _error = null;
          _ready = true;
        });
      }
    }).catchError((Object err) {
      _inFlightRouteLibraries.remove(widget.libraryKey);
      if (mounted) {
        setState(() => _error = err);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return widget.builder(context);
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.refresh_rounded,
                size: 40,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(height: 12),
              const Text(
                'تعذر تحميل الصفحة، يرجى إعادة المحاولة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() => _error = null);
                  _startLoad();
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 80.0),
        child: CircularProgressIndicator(color: AppColors.primaryGreen),
      ),
    );
  }
}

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
            return _DeferredRouteView(
              key: ValueKey('cat_$categoryId'),
              libraryKey: 'category',
              loader: category_lib.loadLibrary,
              builder: (_) => category_lib.CategoryScreen(
                categoryId: categoryId,
                onNavigate: (route) => _handleNavigate(context, route),
              ),
            );
          },
        ),
        GoRoute(
          path: '/product/:id',
          builder: (context, state) {
            final productId = state.pathParameters['id'] ?? 'ac_01';
            final photoParam =
                int.tryParse(state.uri.queryParameters['photo'] ?? '');
            return _DeferredRouteView(
              key: ValueKey('prod_${productId}_${photoParam ?? 0}'),
              libraryKey: 'product',
              loader: product_lib.loadLibrary,
              builder: (_) => product_lib.ProductDetailsScreen(
                productId: productId,
                initialPhotoNumber: photoParam,
                onNavigate: (route) => _handleNavigate(context, route),
              ),
            );
          },
        ),
        GoRoute(
          path: '/contact',
          builder: (context, state) => _DeferredRouteView(
            key: const ValueKey('contact'),
            libraryKey: 'contact',
            loader: contact_lib.loadLibrary,
            builder: (_) => contact_lib.ContactScreen(
              onNavigate: (route) => _handleNavigate(context, route),
            ),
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
