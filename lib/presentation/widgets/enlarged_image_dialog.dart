import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'product_image_view.dart';

/// Opens an image directly enlarged to fill the viewport with a frosted-glass
/// blurred backdrop generated from the same image above/below/around it.
void showEnlargedImageDialog(
  BuildContext context, {
  required String imageUrl,
  String? caption,
}) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (ctx) {
      final size = MediaQuery.of(ctx).size;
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
                      imageUrl: imageUrl,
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
                    onTap: () => Navigator.of(ctx).pop(),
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

                // Sharp enlarged main image
                Center(
                  child: Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: ProductImageView(
                            imageUrl: imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      if (caption != null && caption.trim().isNotEmpty)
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
                            caption,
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
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
