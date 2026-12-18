import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'product_image_view.dart';

/// Opens an image directly enlarged to fill the viewport with a frosted-glass
/// blurred backdrop generated from the same image and pinch/button zoom controls.
void showEnlargedImageDialog(
  BuildContext context, {
  required String imageUrl,
  String? caption,
}) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (ctx) => _EnlargedImageDialog(
      imageUrl: imageUrl,
      caption: caption,
    ),
  );
}

class _EnlargedImageDialog extends StatefulWidget {
  final String imageUrl;
  final String? caption;

  const _EnlargedImageDialog({
    required this.imageUrl,
    this.caption,
  });

  @override
  State<_EnlargedImageDialog> createState() => _EnlargedImageDialogState();
}

class _EnlargedImageDialogState extends State<_EnlargedImageDialog> {
  final TransformationController _transformController =
      TransformationController();

  double get _currentScale => _transformController.value.getMaxScaleOnAxis();

  void _setScale(double targetScale) {
    final clamped = targetScale.clamp(0.8, 4.5);
    setState(() {
      _transformController.value = Matrix4.diagonal3Values(
        clamped,
        clamped,
        1.0,
      );
    });
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: (size.width * 0.94).clamp(280.0, 1120.0),
          height: (size.height * 0.88).clamp(280.0, 960.0),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(60),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withAlpha(80),
              width: 1.2,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Blurred expanded copy of the same image filling top/bottom & sides
              Positioned.fill(
                child: Transform.scale(
                  scale: 1.12,
                  child: ProductImageView(
                    imageUrl: widget.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Frosted glass blur + subtle translucent glass sheen
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withAlpha(42),
                            Colors.black.withAlpha(28),
                            Colors.white.withAlpha(42),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Zoomable foreground image
              Center(
                child: Column(
                  children: [
                    Expanded(
                      child: InteractiveViewer(
                        transformationController: _transformController,
                        minScale: 0.8,
                        maxScale: 4.5,
                        panEnabled: true,
                        scaleEnabled: true,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: ProductImageView(
                            imageUrl: widget.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    if (widget.caption != null &&
                        widget.caption!.trim().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(140),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withAlpha(65),
                          ),
                        ),
                        child: Text(
                          widget.caption!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Zoom In / Out / Reset Controls
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(165),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withAlpha(65)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'تكبير',
                        icon: const Icon(
                          Icons.zoom_in_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => _setScale(_currentScale + 0.5),
                      ),
                      IconButton(
                        tooltip: 'تصغير',
                        icon: const Icon(
                          Icons.zoom_out_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => _setScale(_currentScale - 0.5),
                      ),
                      IconButton(
                        tooltip: 'الحجم الأصلي',
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        onPressed: () => _setScale(1.0),
                      ),
                    ],
                  ),
                ),
              ),

              // Close button
              Positioned(
                top: 10,
                left: 10,
                child: CircleAvatar(
                  backgroundColor: Colors.black.withAlpha(170),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
