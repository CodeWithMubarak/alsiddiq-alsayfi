import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/category_model.dart';

class GlassCategoryCard extends StatefulWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  final double width;
  final double height;

  const GlassCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.width = 780,
    this.height = 440,
  });

  @override
  State<GlassCategoryCard> createState() => _GlassCategoryCardState();
}

class _GlassCategoryCardState extends State<GlassCategoryCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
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
    } else {
      _shimmerController.stop();
    }
  }

  Widget _buildProductThumb(
    String url, {
    double? height,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        height: height,
        width: width,
        fit: fit,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => _buildImagePlaceholder(),
      );
    }
    return Image.network(
      url,
      height: height,
      width: width,
      fit: fit,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => _buildImagePlaceholder(),
    );
  }

  Widget _buildImagePlaceholder() {
    return const Center(
      child: Icon(Icons.ac_unit_rounded, color: Colors.white38, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.category.trioImages.isNotEmpty
        ? widget.category.trioImages
        : [
            widget.category.imageUrl,
            widget.category.imageUrl,
            widget.category.imageUrl,
          ];

    final topImage = images.isNotEmpty ? images[0] : widget.category.imageUrl;
    final bottomImage1 = images.length > 1 ? images[1] : topImage;
    final bottomImage2 = images.length > 2 ? images[2] : topImage;

    final isWide = widget.width >= 620;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _onHoverChanged(true),
      onExit: (_) => _onHoverChanged(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: widget.width,
          height: widget.height,
          // 1. حركة البروز للأمام عند وضع المؤشر (Pop-out in 3D)
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..setTranslationRaw(0.0, _isHovered ? -12.0 : 0.0, 0.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            // 2. توهج وظل عميق ناعم يبرز البطاقة للأمام (Soft deep elevation shadow)
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withAlpha(_isHovered ? 45 : 26),
                blurRadius: _isHovered ? 48 : 30,
                spreadRadius: _isHovered ? 2 : 0,
                offset: Offset(0, _isHovered ? 20 : 12),
              ),
              BoxShadow(
                color: Colors.black.withAlpha(_isHovered ? 18 : 8),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              // مسحة زمردية خفيفة تعكس هوية الصديق الصيفي
              BoxShadow(
                color: AppColors.primaryGreen.withAlpha(_isHovered ? 30 : 10),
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
                  // 3. الإطار الزجاجي الخارجي (رمادي مائل جداً إلى الأبيض مع لمعان بلوري)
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
                          Colors.white.withAlpha(_isHovered ? 245 : 225),
                          const Color(0xFFF3F5F8).withAlpha(_isHovered ? 230 : 210),
                          const Color(0xFFE8EBF1).withAlpha(_isHovered ? 210 : 190),
                          const Color(0xFFDFE3EA).withAlpha(_isHovered ? 190 : 170),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withAlpha(_isHovered ? 255 : 230),
                        width: 2.0,
                      ),
                    ),
                    child: Container(
                      // 4. الإطار الزجاجي الداخلي (Inner Glass Inset Bezel)
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 32 : 20,
                        vertical: isWide ? 24 : 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFFFAFBFC).withAlpha(190),
                            const Color(0xFFF0F3F7).withAlpha(165),
                            const Color(0xFFE5E9F0).withAlpha(150),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withAlpha(_isHovered ? 230 : 180),
                          width: 1.4,
                        ),
                      ),
                      child: isWide
                          ? Row(
                              children: [
                                // 5. الوصف الكلامي وزر العرض جهة اليسار (في RTL)
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // العنوان الكبير المطابق للمثال بخط داكن فخم
                                      Text(
                                        widget.category.effectiveShowcaseTitle,
                                        style: const TextStyle(
                                          color: Color(0xFF1E293B),
                                          fontSize: 27,
                                          fontWeight: FontWeight.w900,
                                          height: 1.35,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      const SizedBox(height: 32),

                                      // زر زجاجي بلوري أنيق: "انقر لعرض المزيد"
                                      AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 26,
                                          vertical: 13,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha(
                                            _isHovered ? 255 : 210,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF0F172A).withAlpha(
                                                _isHovered ? 30 : 15,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Text(
                                          'انقر لعرض المزيد',
                                          style: TextStyle(
                                            color: Color(0xFF1E293B),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: -0.2,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 20),

                                // 6. الصور الثلاث للمنتج جهة اليمين (في RTL) تطفو بشفافية فوق الزجاج
                                Expanded(
                                  flex: 6,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // الصورة العلوية الكبيرة
                                      AnimatedScale(
                                        scale: _isHovered ? 1.03 : 1.0,
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        child: SizedBox(
                                          height: 185,
                                          child: _buildProductThumb(
                                            topImage,
                                            height: 185,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 14),

                                      // الصورتان السفليتان جنبًا إلى جنب
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: AnimatedScale(
                                              scale: _isHovered ? 1.04 : 1.0,
                                              duration: const Duration(
                                                milliseconds: 250,
                                              ),
                                              child: SizedBox(
                                                height: 120,
                                                child: _buildProductThumb(
                                                  bottomImage1,
                                                  height: 120,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: AnimatedScale(
                                              scale: _isHovered ? 1.04 : 1.0,
                                              duration: const Duration(
                                                milliseconds: 250,
                                              ),
                                              child: SizedBox(
                                                height: 120,
                                                child: _buildProductThumb(
                                                  bottomImage2,
                                                  height: 120,
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          // Mobile Layout
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Top image
                                SizedBox(
                                  height: 140,
                                  child: _buildProductThumb(
                                    topImage,
                                    height: 140,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Bottom 2 images
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 85,
                                        child: _buildProductThumb(
                                          bottomImage1,
                                          height: 85,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: SizedBox(
                                        height: 85,
                                        child: _buildProductThumb(
                                          bottomImage2,
                                          height: 85,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  widget.category.effectiveShowcaseTitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withAlpha(220),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF0F172A).withAlpha(15),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Text(
                                    'انقر لعرض المزيد',
                                    style: TextStyle(
                                      color: Color(0xFF1E293B),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  // 7. لمعة ضوئية زجاجية بيضاء متحركة فوق الزجاج عند تمرير المؤشر
                  AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      if (!_isHovered && _shimmerController.value == 0) {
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
