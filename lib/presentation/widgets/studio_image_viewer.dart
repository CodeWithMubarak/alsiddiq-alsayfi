import 'package:flutter/material.dart';
import 'product_image_view.dart';

/// Opens a frameless full-screen mobile-studio photo viewer with ultra-crisp
/// 4K high-resolution rendering, smooth 2-finger pinch-to-zoom (up to 8.0x),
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
  bool _isCurrentPageZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.images.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            physics: _isCurrentPageZoomed
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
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
                onZoomStateChanged: (isZoomed) {
                  if (index == _currentIndex &&
                      isZoomed != _isCurrentPageZoomed) {
                    setState(() => _isCurrentPageZoomed = isZoomed);
                  }
                },
              );
            },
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

  const _StudioZoomPage({
    required this.imageUrl,
    required this.onZoomStateChanged,
  });

  @override
  State<_StudioZoomPage> createState() => _StudioZoomPageState();
}

class _StudioZoomPageState extends State<_StudioZoomPage>
    with SingleTickerProviderStateMixin {
  /// Oversample factor lays the image out at 3.5x larger logical pixels so
  /// CanvasKit/Skia rasterizes and samples full 4K native resolution when zoomed.
  static const double _oversample = 3.5;
  static const double _baseScale = 1.0 / _oversample;
  static const double _maxVisualScale = 8.0;

  late final TransformationController _transformController;
  late final AnimationController _animController;
  Animation<Matrix4>? _matrixAnimation;
  Offset? _doubleTapPos;
  bool _wasZoomed = false;

  Matrix4 get _identityMatrix =>
      Matrix4.diagonal3Values(_baseScale, _baseScale, 1.0);

  double get _visualScale =>
      _transformController.value.getMaxScaleOnAxis() * _oversample;

  bool get _isZoomed => _visualScale > 1.05;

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
            minScale: _baseScale,
            maxScale: _maxVisualScale / _oversample,
            panEnabled: _isZoomed,
            scaleEnabled: true,
            boundaryMargin: EdgeInsets.zero,
            child: SizedBox(
              width: childW,
              height: childH,
              child: ProductImageView(
                imageUrl: widget.imageUrl,
                width: childW,
                height: childH,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
}
