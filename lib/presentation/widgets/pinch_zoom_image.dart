import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Custom [ScaleGestureRecognizer] that lets single-finger vertical/horizontal
/// page scrolls pass through seamlessly while the image is at natural 1.0x size,
/// yet immediately captures 2-finger pinch gestures and single-finger panning
/// whenever the image is zoomed in.
class _SmartPinchScaleRecognizer extends ScaleGestureRecognizer {
  final bool Function() allowSingleFingerPan;
  final Set<int> _downPointers = <int>{};
  Offset? _initialDownPos;

  _SmartPinchScaleRecognizer({
    required this.allowSingleFingerPan,
  });

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _downPointers.add(event.pointer);
    _initialDownPos ??= event.position;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerUpEvent || event is PointerCancelEvent) {
      _downPointers.remove(event.pointer);
      if (_downPointers.isEmpty) {
        _initialDownPos = null;
      }
    } else if (event is PointerMoveEvent &&
        !allowSingleFingerPan() &&
        _downPointers.length < 2 &&
        _initialDownPos != null &&
        (event.position - _initialDownPos!).distance > 10.0) {
      resolve(GestureDisposition.rejected);
    }
    super.handleEvent(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _downPointers.clear();
    _initialDownPos = null;
    super.didStopTrackingLastPointer(pointer);
  }
}

/// Inline gallery-style pinch-to-zoom wrapper for catalog images.
///
/// Renders images cleanly in place at 1.0x natural scale, supports smooth
/// two-finger pinch out/in, all-direction panning while zoomed, and smooth
/// reset back to 1.0x without opening any popup modal or sudden tap zoom.
class PinchZoomImage extends StatefulWidget {
  final Widget child;
  final double minScale;
  final double maxScale;
  final Clip clipBehavior;

  const PinchZoomImage({
    super.key,
    required this.child,
    this.minScale = 1.0,
    this.maxScale = 5.0,
    this.clipBehavior = Clip.hardEdge,
  });

  @override
  State<PinchZoomImage> createState() => PinchZoomImageState();
}

class PinchZoomImageState extends State<PinchZoomImage>
    with SingleTickerProviderStateMixin {
  Matrix4 _matrix = Matrix4.identity();
  late final AnimationController _resetController;
  Animation<Matrix4>? _resetAnimation;

  double _startScale = 1.0;
  Offset _lastFocal = Offset.zero;

  double get currentScale => _matrix.getMaxScaleOnAxis();
  bool get _isZoomed => currentScale > 1.04;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
        if (_resetAnimation != null) {
          setState(() {
            _matrix = _resetAnimation!.value;
          });
        }
      });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _animateToIdentity() {
    _resetAnimation = Matrix4Tween(
      begin: _matrix.clone(),
      end: Matrix4.identity(),
    ).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _resetController.forward(from: 0);
  }

  Matrix4 _clampMatrix(Matrix4 candidate) {
    final renderObj = context.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) {
      return candidate;
    }
    final size = renderObj.size;
    final s = candidate.getMaxScaleOnAxis();
    if (s <= 1.001) {
      return Matrix4.identity();
    }
    final minTx = -(s - 1.0) * size.width;
    final minTy = -(s - 1.0) * size.height;
    final tx = candidate.storage[12].clamp(minTx, 0.0);
    final ty = candidate.storage[13].clamp(minTy, 0.0);
    final clamped = candidate.clone();
    clamped.setTranslationRaw(tx, ty, 0.0);
    return clamped;
  }

  void _handleScaleStart(ScaleStartDetails details) {
    if (_resetController.isAnimating) {
      _resetController.stop();
    }
    _startScale = currentScale;
    _lastFocal = details.localFocalPoint;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    // Never pan or move abruptly from single-finger touch while unzoomed.
    if (!_isZoomed &&
        details.pointerCount < 2 &&
        (details.scale - 1.0).abs() < 0.01) {
      return;
    }

    final current = currentScale;
    final desired =
        (_startScale * details.scale).clamp(widget.minScale, widget.maxScale);
    final stepScale = desired / current;
    final panDelta = details.localFocalPoint - _lastFocal;
    final focal = details.localFocalPoint;

    Matrix4 next = _matrix.clone();
    next = Matrix4.translationValues(panDelta.dx, panDelta.dy, 0.0) * next;
    next = Matrix4.translationValues(focal.dx, focal.dy, 0.0) *
        Matrix4.diagonal3Values(stepScale, stepScale, 1.0) *
        Matrix4.translationValues(-focal.dx, -focal.dy, 0.0) *
        next;

    setState(() {
      _matrix = _clampMatrix(next);
      _lastFocal = details.localFocalPoint;
    });
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    if (currentScale <= 1.04) {
      _animateToIdentity();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      clipBehavior: widget.clipBehavior,
      child: Stack(
        children: [
          RawGestureDetector(
            gestures: <Type, GestureRecognizerFactory>{
              _SmartPinchScaleRecognizer:
                  GestureRecognizerFactoryWithHandlers<
                      _SmartPinchScaleRecognizer>(
                () => _SmartPinchScaleRecognizer(
                  allowSingleFingerPan: () => _isZoomed,
                ),
                (_SmartPinchScaleRecognizer instance) {
                  instance
                    ..onStart = _handleScaleStart
                    ..onUpdate = _handleScaleUpdate
                    ..onEnd = _handleScaleEnd;
                },
              ),
            },
            child: Transform(
              transform: _matrix,
              alignment: Alignment.topLeft,
              child: widget.child,
            ),
          ),
          if (_isZoomed)
            Positioned(
              top: 8,
              left: 8,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _animateToIdentity,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.textBlack.withAlpha(185),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withAlpha(80),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.close_fullscreen_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'إعادة الحجم',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
