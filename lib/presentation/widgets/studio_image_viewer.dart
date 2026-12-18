import 'package:flutter/material.dart';
import 'product_image_view.dart';

/// Opens a frameless full-screen mobile-studio photo viewer with smooth
/// 2-finger pinch-to-zoom, panning in all directions, double-tap toggle zoom,
/// and swipe navigation across product images.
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

class _StudioImageViewerState extends State<StudioImageViewer>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late int _currentIndex;

  final TransformationController _transformController =
      TransformationController();
  late final AnimationController _animController;
  Animation<Matrix4>? _matrixAnimation;
  Offset? _doubleTapPosition;

  bool get _isZoomed =>
      _transformController.value.getMaxScaleOnAxis() > 1.05;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_matrixAnimation != null) {
          _transformController.value = _matrixAnimation!.value;
        }
      });
    _transformController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    _pageController.dispose();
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

  void _handleDoubleTap() {
    if (_isZoomed) {
      _animateToMatrix(Matrix4.identity());
      return;
    }
    final tapPos = _doubleTapPosition ?? Offset.zero;
    const double targetScale = 2.5;
    final zoomed = Matrix4.identity()
      ..translateByDouble(-tapPos.dx * (targetScale - 1), -tapPos.dy * (targetScale - 1), 0, 1)
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);
    _animateToMatrix(zoomed);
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
            physics: _isZoomed
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            itemCount: total,
            onPageChanged: (index) {
              _animController.stop();
              _transformController.value = Matrix4.identity();
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return GestureDetector(
                onDoubleTapDown: (details) {
                  _doubleTapPosition = details.localPosition;
                },
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: 1.0,
                  maxScale: 5.0,
                  panEnabled: true,
                  scaleEnabled: true,
                  boundaryMargin: EdgeInsets.zero,
                  child: SizedBox.expand(
                    child: ProductImageView(
                      imageUrl: widget.images[index],
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              );
            },
          ),

          // Frameless minimal top controls (Close button & page index)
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
