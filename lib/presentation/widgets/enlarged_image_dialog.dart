import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'product_image_view.dart';

/// Opens the official image enlarged in a tight 1:1 square modal with no
/// extra empty space above/below, supporting pinch/scroll zoom in & out.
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

class _EnlargedImageDialog extends StatelessWidget {
  final String imageUrl;
  final String? caption;

  const _EnlargedImageDialog({
    required this.imageUrl,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double squareSide = math
        .min(size.width * 0.94, size.height * 0.84)
        .clamp(260.0, 820.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: squareSide,
          height: squareSide,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: Colors.white,
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.5,
                    panEnabled: true,
                    scaleEnabled: true,
                    child: ProductImageView(
                      imageUrl: imageUrl,
                      width: squareSide,
                      height: squareSide,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (caption != null && caption!.trim().isNotEmpty)
                Positioned(
                  bottom: 10,
                  right: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(155),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      caption!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 8,
                left: 8,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.black.withAlpha(165),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 20,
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
