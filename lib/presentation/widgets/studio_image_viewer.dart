import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../data/services/catalog_service.dart';
import 'product_image_view.dart';

/// Opens a frameless full-screen mobile-studio photo viewer with ultra-crisp
/// high-resolution rendering, smooth 2-finger pinch-to-zoom (up to 6.0x),
/// panning in all directions, double-tap toggle zoom, and swipe navigation.
void openStudioImageViewer(
  BuildContext context, {
  required List<String> images,
  int initialIndex = 0,
}) {
  if (images.isEmpty) return;
  final safeIndex = initialIndex.clamp(0, images.length - 1);

  Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (ctx, animation, secondaryAnimation) => FadeTransition(
        opacity: animation,
        child: StudioImageViewer(
          images: images,
          initialIndex: safeIndex,
        ),
      ),
    ),
  );
}

class StudioImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const StudioImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
  });

  @override
  State<StudioImageViewer> createState() => _StudioImageViewerState();
}

class _StudioImageViewerState extends State<StudioImageViewer> {
  late final PageController _pageController;
  late int _currentIndex;
  int _swipeStartIndex = 0;
  bool _isCurrentPageZoomed = false;
  double _dragAccumulatedDx = 0.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _swipeStartIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleSwipeStart() {
    _dragAccumulatedDx = 0.0;
    _swipeStartIndex = _currentIndex;
  }

  void _handleSwipeUpdate(double dx, bool isRtl) {
    if (!_pageController.hasClients || _isCurrentPageZoomed) return;
    final pos = _pageController.position;
    final delta = isRtl ? dx : -dx;
    _dragAccumulatedDx += delta;
    final nextOffset = (_pageController.offset + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    _pageController.jumpTo(nextOffset);
  }

  void _handleSwipeEnd(double velocityX, bool isRtl, double viewportWidth) {
    if (!_pageController.hasClients) return;
    final directedVelocity = isRtl ? velocityX : -velocityX;
    int target = _swipeStartIndex;
    if (directedVelocity > 300 || _dragAccumulatedDx > viewportWidth * 0.18) {
      target = (_swipeStartIndex + 1).clamp(0, widget.images.length - 1);
    } else if (directedVelocity < -300 ||
        _dragAccumulatedDx < -viewportWidth * 0.18) {
      target = (_swipeStartIndex - 1).clamp(0, widget.images.length - 1);
    }
    _dragAccumulatedDx = 0.0;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _goToPage(int target) {
    if (target < 0 || target >= widget.images.length) return;
    setState(() {
      _currentIndex = target;
      _isCurrentPageZoomed = false;
    });
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.images.length;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final viewportWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: total,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
                _isCurrentPageZoomed = false;
              });
            },
            itemBuilder: (context, index) {
              return _StudioZoomPage(
                imageUrl: widget.images[index],
                onSwipeStart: _handleSwipeStart,
                onSwipeUpdate: (dx) => _handleSwipeUpdate(dx, isRtl),
                onSwipeEnd: (vx) => _handleSwipeEnd(vx, isRtl, viewportWidth),
                onZoomStateChanged: (isZoomed) {
                  if (index == _currentIndex &&
                      isZoomed != _isCurrentPageZoomed) {
                    setState(() => _isCurrentPageZoomed = isZoomed);
                  }
                },
              );
            },
          ),

          if (total > 1 && !_isCurrentPageZoomed && _currentIndex > 0)
            Positioned(
              right: 12,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(115),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    tooltip: 'الصورة السابقة',
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () => _goToPage(_currentIndex - 1),
                  ),
                ),
              ),
            ),

          if (total > 1 && !_isCurrentPageZoomed && _currentIndex < total - 1)
            Positioned(
              left: 12,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(115),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    tooltip: 'الصورة التالية',
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () => _goToPage(_currentIndex + 1),
                  ),
                ),
              ),
            ),

          // Frameless minimal top controls (Close button & page counter)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (total > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(140),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_currentIndex + 1} / $total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(140),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        tooltip: 'إغلاق',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioZoomPage extends StatefulWidget {
  final String imageUrl;
  final ValueChanged<bool> onZoomStateChanged;
  final VoidCallback onSwipeStart;
  final ValueChanged<double> onSwipeUpdate;
  final ValueChanged<double> onSwipeEnd;

  const _StudioZoomPage({
    required this.imageUrl,
    required this.onZoomStateChanged,
    required this.onSwipeStart,
    required this.onSwipeUpdate,
    required this.onSwipeEnd,
  });

  @override
  State<_StudioZoomPage> createState() => _StudioZoomPageState();
}

class _StudioZoomPageState extends State<_StudioZoomPage>
    with SingleTickerProviderStateMixin {
  /// Oversample factor lays the image out at 2.5x larger logical pixels so
  /// CanvasKit/Skia rasterizes and samples full native high-res edges when zoomed.
  static const double _oversample = 2.5;
  static const double _baseScale = 1.0 / _oversample;
  static const double _maxVisualScale = 6.0;

  late final TransformationController _transformController;
  late final AnimationController _animController;
  Animation<Matrix4>? _matrixAnimation;
  Offset? _doubleTapPos;
  bool _wasZoomed = false;
  bool _isSwipingPage = false;

  Matrix4 get _identityMatrix =>
      Matrix4.diagonal3Values(_baseScale, _baseScale, 1.0);

  double get _matrixScale {
    final s = _transformController.value.storage;
    return math.sqrt(s[0] * s[0] + s[1] * s[1]);
  }

  double get _visualScale => _matrixScale * _oversample;

  bool get _isZoomed => _visualScale > 1.12;

  @override
  void initState() {
    super.initState();
    _transformController = TransformationController(_identityMatrix);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_matrixAnimation != null) {
          _transformController.value = _matrixAnimation!.value;
        }
      });
    _transformController.addListener(_handleMatrixChanged);
  }

  void _handleMatrixChanged() {
    final zoomedNow = _isZoomed;
    if (zoomedNow != _wasZoomed) {
      _wasZoomed = zoomedNow;
      widget.onZoomStateChanged(zoomedNow);
      if (mounted) setState(() {});
    }
  }

  void _handleInteractionStart(ScaleStartDetails details) {
    _isSwipingPage = details.pointerCount == 1 && !_isZoomed;
    if (_isSwipingPage) {
      widget.onSwipeStart();
    }
  }

  void _handleInteractionUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount >= 2) {
      _isSwipingPage = false;
      return;
    }
    if (_isSwipingPage && !_isZoomed && details.pointerCount == 1) {
      _transformController.value = _identityMatrix;
      widget.onSwipeUpdate(details.focalPointDelta.dx);
    }
  }

  void _handleInteractionEnd(ScaleEndDetails details) {
    if (_isSwipingPage && !_isZoomed) {
      _isSwipingPage = false;
      widget.onSwipeEnd(details.velocity.pixelsPerSecond.dx);
    }
    _isSwipingPage = false;
    if (_visualScale < 1.16) {
      _wasZoomed = false;
      widget.onZoomStateChanged(false);
      _animateToMatrix(_identityMatrix);
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _transformController.removeListener(_handleMatrixChanged);
    _transformController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _animateToMatrix(Matrix4 target) {
    _matrixAnimation = Matrix4Tween(
      begin: _transformController.value.clone(),
      end: target,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward(from: 0);
  }

  void _handleDoubleTap(Size viewportSize) {
    if (_isZoomed) {
      _animateToMatrix(_identityMatrix);
      return;
    }
    const double targetVisualScale = 2.8;
    const double targetMatrixScale = targetVisualScale / _oversample;
    final tap = _doubleTapPos ??
        Offset(viewportSize.width / 2, viewportSize.height / 2);

    final minTx = -(targetVisualScale - 1.0) * viewportSize.width;
    final minTy = -(targetVisualScale - 1.0) * viewportSize.height;
    final tx = (-tap.dx * (targetVisualScale - 1.0)).clamp(minTx, 0.0);
    final ty = (-tap.dy * (targetVisualScale - 1.0)).clamp(minTy, 0.0);

    final target = Matrix4.identity()
      ..setTranslationRaw(tx, ty, 0.0)
      ..scaleByDouble(targetMatrixScale, targetMatrixScale, 1.0, 1.0);
    _animateToMatrix(target);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vw = constraints.maxWidth;
        final vh = constraints.maxHeight;
        final childW = vw * _oversample;
        final childH = vh * _oversample;

        return GestureDetector(
          onDoubleTapDown: (details) {
            _doubleTapPos = details.localPosition;
          },
          onDoubleTap: () => _handleDoubleTap(Size(vw, vh)),
          child: InteractiveViewer(
            transformationController: _transformController,
            constrained: false,
            minScale: _baseScale * 0.85,
            maxScale: _maxVisualScale / _oversample,
            panEnabled: true,
            scaleEnabled: true,
            onInteractionStart: _handleInteractionStart,
            onInteractionUpdate: _handleInteractionUpdate,
            onInteractionEnd: _handleInteractionEnd,
            boundaryMargin: EdgeInsets.zero,
            child: SizedBox(
              width: childW,
              height: childH,
              child: _buildProgressiveZoomImage(
                trimmedUrl: widget.imageUrl.trim(),
                width: childW,
                height: childH,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressiveZoomImage({
    required String trimmedUrl,
    required double width,
    required double height,
  }) {
    final fastUrl = AppAssets.fastDisplayAssetFor(trimmedUrl);
    return ListenableBuilder(
      listenable: CatalogService.instance,
      builder: (context, _) {
        final effectiveUrl = CatalogService.instance.resolveTokenIfCached(
          trimmedUrl,
        );
        final resolvedFast = AppAssets.fastDisplayAssetFor(effectiveUrl);
        final placeholder = (resolvedFast != effectiveUrl &&
                resolvedFast.startsWith('assets/'))
            ? resolvedFast
            : (fastUrl != effectiveUrl && fastUrl.startsWith('assets/')
                ? fastUrl
                : null);

        if (effectiveUrl.startsWith('data:image') && placeholder != null) {
          return Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              Image.asset(
                placeholder,
                width: width,
                height: height,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                isAntiAlias: true,
                filterQuality: FilterQuality.high,
              ),
              ProductImageView(
                imageUrl: effectiveUrl,
                width: width,
                height: height,
                fit: BoxFit.contain,
              ),
            ],
          );
        }

        return ProductImageView(
          imageUrl: effectiveUrl,
          fastPlaceholderUrl: placeholder,
          width: width,
          height: height,
          fit: BoxFit.contain,
        );
      },
    );
  }
}
