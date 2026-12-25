import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/category_model.dart';
import '../../data/services/site_content_service.dart';
import 'product_image_view.dart';

class GlassCategoryCard extends StatefulWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool isActive;

  const GlassCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.width = 780,
    this.height = 440,
    this.isActive = false,
  });

  @override
  State<GlassCategoryCard> createState() => _GlassCategoryCardState();
}

class _GlassCategoryCardState extends State<GlassCategoryCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _shimmerController;

  bool get _isEngaged => _isHovered || _isPressed || widget.isActive;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.isActive) {
      _shimmerController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant GlassCategoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _shimmerController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  void _onHoverChanged(bool hovered) {
    setState(() => _isHovered = hovered);
    if (hovered) {
      _shimmerController.forward(from: 0.0);
    } else if (!_isEngaged) {
      _shimmerController.stop();
    }
  }

  Widget _buildProductThumb(
    String url, {
    double? height,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    final int decodeHeight = height != null
        ? (height * 2.5).round().clamp(240, 900)
        : 720;
    return ProductImageView(
      imageUrl: AppAssets.previewAssetFor(url),
      height: height,
      width: width,
      fit: fit,
      cacheHeight: decodeHeight,
      placeholder: const Center(
        child: Icon(Icons.ac_unit_rounded, color: Colors.black26, size: 40),
      ),
    );
  }

  Widget _buildImagesShowcase(
    List<String> images, {
    required double availHeight,
    required bool isWide,
  }) {
    final topImage = images.isNotEmpty ? images[0] : widget.category.imageUrl;

    if (images.length == 1) {
      final h = (availHeight * 0.96).clamp(110.0, 360.0);
      return Center(
        child: AnimatedScale(
          scale: _isEngaged ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 250),
          child: SizedBox(
            width: double.infinity,
            height: h,
            child: _buildProductThumb(topImage, height: h),
          ),
        ),
      );
    }

    if (images.length == 2) {
      final gap = (availHeight * 0.04).clamp(6.0, 14.0);
      final itemH = ((availHeight - gap) * 0.48).clamp(65.0, 165.0);
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: _isEngaged ? 1.03 : 1.0,
            duration: const Duration(milliseconds: 250),
            child: SizedBox(
              height: itemH,
              child: _buildProductThumb(topImage, height: itemH),
            ),
          ),
          SizedBox(height: gap),
          AnimatedScale(
            scale: _isEngaged ? 1.04 : 1.0,
            duration: const Duration(milliseconds: 250),
            child: SizedBox(
              height: itemH,
              child: _buildProductThumb(images[1], height: itemH),
            ),
          ),
        ],
      );
    }

    final bottomImage1 = images[1];
    final bottomImage2 = images[2];
    final gap = (availHeight * 0.04).clamp(6.0, 14.0);
    final topH = ((availHeight - gap) * 0.56).clamp(75.0, 190.0);
    final botH = ((availHeight - gap) * 0.39).clamp(55.0, 130.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: _isEngaged ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 250),
          child: SizedBox(
            height: topH,
            child: _buildProductThumb(topImage, height: topH),
          ),
        ),
        SizedBox(height: gap),
        Row(
          textDirection: TextDirection.ltr,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: AnimatedScale(
                scale: _isEngaged ? 1.04 : 1.0,
                duration: const Duration(milliseconds: 250),
                child: SizedBox(
                  height: botH,
                  child: _buildProductThumb(bottomImage1, height: botH),
                ),
              ),
            ),
            SizedBox(width: isWide ? 14 : 10),
            Expanded(
              child: AnimatedScale(
                scale: _isEngaged ? 1.04 : 1.0,
                duration: const Duration(milliseconds: 250),
                child: SizedBox(
                  height: botH,
                  child: _buildProductThumb(bottomImage2, height: botH),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.category.trioImages.isNotEmpty
        ? widget.category.trioImages
        : [widget.category.imageUrl];

    final isWide = widget.width >= 430;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _onHoverChanged(true),
      onExit: (_) => _onHoverChanged(false),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) {
          setState(() => _isPressed = true);
          _shimmerController.forward(from: 0.0);
        },
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: widget.width,
          height: widget.height,
          // 1. حركة البروز للأمام عند وضع المؤشر أو التمرير في الجوال (Pop-out in 3D)
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..setTranslationRaw(0.0, _isEngaged ? -12.0 : 0.0, 0.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            // 2. توهج وظل عميق ناعم يبرز البطاقة للأمام (Soft deep elevation shadow)
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withAlpha(_isEngaged ? 45 : 26),
                blurRadius: _isEngaged ? 48 : 30,
                spreadRadius: _isEngaged ? 2 : 0,
                offset: Offset(0, _isEngaged ? 20 : 12),
              ),
              BoxShadow(
                color: Colors.black.withAlpha(_isEngaged ? 18 : 8),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              // مسحة زمردية خفيفة تعكس هوية الصديق الصيفي
              BoxShadow(
                color: AppColors.primaryGreen.withAlpha(_isEngaged ? 30 : 10),
                blurRadius: 36,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Stack(
                children: [
                  // 3. الإطار الزجاجي الخارجي (رمادي مائل جداً إلى الأبيض شفاف ليبرز فوق الخلفية الخضراء الفاتحة)
                  Container(
                    width: widget.width,
                    height: widget.height,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withAlpha(_isEngaged ? 225 : 195),
                          const Color(0xFFF3F5F8).withAlpha(_isEngaged ? 205 : 175),
                          const Color(0xFFE8EBF1).withAlpha(_isEngaged ? 185 : 155),
                          const Color(0xFFDFE3EA).withAlpha(_isEngaged ? 170 : 140),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withAlpha(_isEngaged ? 255 : 225),
                        width: 2.0,
                      ),
                    ),
                    child: Container(
                      // 4. الإطار الزجاجي الداخلي (Inner Glass Inset Bezel - رمادي أبيض زجاجي ناعم)
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? (widget.width >= 620 ? 32 : 18) : 16,
                        vertical: isWide ? (widget.height >= 360 ? 24 : 14) : 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFFAFBFC).withAlpha(_isEngaged ? 200 : 175),
                            const Color(0xFFF0F3F7).withAlpha(_isEngaged ? 180 : 155),
                            const Color(0xFFE5E9F0).withAlpha(_isEngaged ? 165 : 140),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withAlpha(_isEngaged ? 235 : 185),
                          width: 1.4,
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, innerConstraints) {
                          final innerH = innerConstraints.maxHeight;
                          final innerW = innerConstraints.maxWidth;
                          final isSideBySide = innerW >= 400;

                          if (isSideBySide) {
                            final titleSize =
                                (innerH * 0.068).clamp(16.0, 27.0);
                            final gapBetween =
                                (innerH * 0.075).clamp(12.0, 32.0);
                            return Row(
                              children: [
                                // 5. الوصف الكلامي وزر العرض جهة اليسار (في RTL)
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        widget.category.effectiveShowcaseTitle,
                                        style: TextStyle(
                                          color: const Color(0xFF1E293B),
                                          fontSize: titleSize,
                                          fontWeight: FontWeight.w900,
                                          height: 1.3,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      SizedBox(height: gapBetween),
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: innerH >= 320 ? 26 : 18,
                                          vertical: innerH >= 320 ? 13 : 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(
                                            _isEngaged ? 255 : 210,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF0F172A)
                                                  .withAlpha(
                                                _isEngaged ? 30 : 15,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          SiteContentService.instance.text(
                                            'homeCardActionLabel',
                                            'انقر لعرض المزيد',
                                          ),
                                          style: TextStyle(
                                            color: const Color(0xFF1E293B),
                                            fontSize:
                                                innerH >= 320 ? 15.0 : 13.0,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(width: innerW >= 540 ? 20 : 12),

                                // 6. صور المنتج جهة اليمين (في RTL) تطفو بشفافية فوق الزجاج وتتناغم مع العرض والطول
                                Expanded(
                                  flex: 6,
                                  child: _buildImagesShowcase(
                                    images,
                                    availHeight: innerH,
                                    isWide: true,
                                  ),
                                ),
                              ],
                            );
                          }

                          // Portrait Mobile Layout (proportional height for images!)
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (ctx, imgBox) {
                                    return _buildImagesShowcase(
                                      images,
                                      availHeight: imgBox.maxHeight,
                                      isWide: false,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.category.effectiveShowcaseTitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF1E293B),
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(
                                    _isEngaged ? 255 : 215,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0F172A).withAlpha(
                                        _isEngaged ? 30 : 15,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  SiteContentService.instance.text(
                                    'homeCardActionLabel',
                                    'انقر لعرض المزيد',
                                  ),
                                  style: const TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  // 7. لمعة ضوئية زجاجية بيضاء متحركة فوق الزجاج عند تمرير المؤشر أو السحب
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      if (!_isEngaged && _shimmerController.value == 0) {
                        return const SizedBox.shrink();
                      }
                      final shimmerPos =
                          (_shimmerController.value * 2.2 - 0.6) * widget.width;

                      return Positioned.fill(
                        child: IgnorePointer(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: Transform.translate(
                              offset: Offset(shimmerPos, 0),
                              child: Transform.rotate(
                                angle: 0.35,
                                child: Container(
                                  width: 90,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.white.withAlpha(0),
                                        Colors.white.withAlpha(85),
                                        Colors.white.withAlpha(0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
