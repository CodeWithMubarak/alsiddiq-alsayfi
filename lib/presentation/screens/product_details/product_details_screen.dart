import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/mock_data/factory_data.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/site_content_service.dart';
import '../../widgets/product_image_view.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/studio_image_viewer.dart';

class ProductDetailsScreen extends StatelessWidget {
  final String productId;
  final Function(String route) onNavigate;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CatalogService.instance,
        SiteContentService.instance,
      ]),
      builder: (context, _) {
        final product = CatalogService.instance.getProductById(productId) ??
            FactoryData.getProductById(productId);
        final isDesktop = ResponsiveLayout.isDesktop(context);
        final content = SiteContentService.instance;

        if (product == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(60.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inventory_2_outlined,
                      size: 64, color: AppColors.secondaryBrown),
                  const SizedBox(height: 16),
                  Text(
                    content.text('productNotFoundMsg', 'المنتج غير موجود'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => onNavigate('/'),
                    child: Text(
                      content.text('backToHome', AppStrings.backToHome),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final category =
            CatalogService.instance.getCategoryById(product.categoryId) ??
                FactoryData.getCategoryById(product.categoryId);

        return _buildVerticalGalleryBody(
          context,
          product,
          category,
          isDesktop,
        );
      },
    );
  }

  Widget _buildBreadcrumbs(dynamic category, ProductModel product) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        TextButton(
          onPressed: () => onNavigate('/'),
          child: Text(
            SiteContentService.instance.text('backToHome', AppStrings.backToHome),
          ),
        ),
        const Text(' / '),
        if (category != null) ...[
          TextButton(
            onPressed: () => onNavigate('/category/${category.id}'),
            child: Text(category.title),
          ),
          const Text(' / '),
        ],
        Text(
          product.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textBlack,
          ),
        ),
      ],
    );
  }

  Future<void> _launchExternalUri(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildVerticalGalleryBody(
    BuildContext context,
    ProductModel product,
    dynamic category,
    bool isDesktop,
  ) {
    final images = _collectProductImages(product);
    final whatsappMsg = Uri.encodeComponent(
      'السلام عليكم ورحمة الله وبركاته، أود الاستفسار وطلب ${product.name} من الصديق الصيفي.',
    );

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 64.0 : 16.0,
          vertical: 32.0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBreadcrumbs(category, product),
                const SizedBox(height: 16),

                // Title Only
                Center(
                  child: Text(
                    product.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isDesktop ? 32 : 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textBlack,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Vertical Natural Image Stack (tap opens frameless mobile-studio Pinch-to-Zoom)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 740),
                    child: Column(
                      children: [
                        for (int i = 0; i < images.length; i++) ...[
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => openStudioImageViewer(
                              context,
                              images: images,
                              initialIndex: i,
                            ),
                            child: ProductImageView(
                              imageUrl: images[i],
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                          if (i < images.length - 1) const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                if (product.shortDescription.trim().isNotEmpty ||
                    product.detailedDescription.trim().isNotEmpty ||
                    product.specifications.isNotEmpty) ...[
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 740),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (product.shortDescription.trim().isNotEmpty ||
                              product.detailedDescription.trim().isNotEmpty ||
                              product.code.trim().isNotEmpty ||
                              product.badge.trim().isNotEmpty)
                            Container(
                              padding: EdgeInsets.all(isDesktop ? 24 : 18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border:
                                    Border.all(color: AppColors.borderLight),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (product.code.trim().isNotEmpty ||
                                      product.badge.trim().isNotEmpty)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          if (product.code.trim().isNotEmpty)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors
                                                    .primaryGreenSurface,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: AppColors.primaryGreen
                                                      .withAlpha(60),
                                                ),
                                              ),
                                              child: Text(
                                                '${SiteContentService.instance.text('productCodePrefix', AppStrings.productCode)}${product.code}',
                                                style: const TextStyle(
                                                  color: AppColors.primaryGreen,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          if (product.badge.trim().isNotEmpty)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryGreen,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                product.badge,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  if (product.shortDescription
                                      .trim()
                                      .isNotEmpty)
                                    Text(
                                      product.shortDescription,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.secondaryBrown,
                                        height: 1.6,
                                      ),
                                    ),
                                  if (product.shortDescription
                                          .trim()
                                          .isNotEmpty &&
                                      product.detailedDescription
                                          .trim()
                                          .isNotEmpty)
                                    const SizedBox(height: 10),
                                  if (product.detailedDescription
                                      .trim()
                                      .isNotEmpty)
                                    Text(
                                      product.detailedDescription,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        color: AppColors.textDark,
                                        height: 1.7,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          if (product.specifications.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            _buildSpecificationsTable(product),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ] else
                  const SizedBox(height: 8),

                // Direct Phone & WhatsApp Inquiry Box
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 740),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(isDesktop ? 28 : 20),
                      decoration: BoxDecoration(
                        gradient: AppColors.greenGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryGreen.withAlpha(55),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Builder(
                        builder: (context) {
                          final content = SiteContentService.instance;
                          final wa1 = content.nonEmptyText(
                            'whatsappPrimary',
                            '777416219',
                          );
                          final wa2 = content.nonEmptyText(
                            'whatsappSecondary',
                            '780461000',
                          );
                          final tel1 = content.nonEmptyText(
                            'landlinePrimary',
                            '05 416219',
                          );
                          final tel2 = content.nonEmptyText(
                            'landlineSecondary',
                            '05 461000',
                          );
                          final cleanWa1 = wa1.replaceAll(RegExp(r'\s+'), '');
                          final cleanWa2 = wa2.replaceAll(RegExp(r'\s+'), '');
                          final cleanTel1 = tel1.replaceAll(RegExp(r'\s+'), '');
                          final cleanTel2 = tel2.replaceAll(RegExp(r'\s+'), '');

                          return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.support_agent_rounded,
                                  color: Colors.white, size: 26),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  content.text(
                                    'directInquiryTitle',
                                    'للاستفسار والطلب المباشر',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${content.text('directInquirySubtitle', 'للاستفسار عن السعر والتفاصيل أو طلب المنتج، تواصل معنا مباشرة عبر الواتساب أو بالاتصال بالأرقام التالية:')} (${product.name})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _CompactWhatsAppButton(
                                label: 'واتساب: $wa1',
                                baseColor: const Color(0xFF25D366),
                                hoverColor: const Color(0xFF2BE06F),
                                onPressed: () => _launchExternalUri(
                                  'https://wa.me/967$cleanWa1?text=$whatsappMsg',
                                ),
                              ),
                              _CompactWhatsAppButton(
                                label: 'واتساب: $wa2',
                                baseColor: const Color(0xFF128C7E),
                                hoverColor: const Color(0xFF16A090),
                                onPressed: () => _launchExternalUri(
                                  'https://wa.me/967$cleanWa2?text=$whatsappMsg',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _launchExternalUri('tel:$cleanWa1'),
                                icon: const Icon(Icons.phone_rounded,
                                    color: Colors.white),
                                label: Text('اتصال: $wa1'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _launchExternalUri('tel:$cleanWa2'),
                                icon: const Icon(Icons.phone_rounded,
                                    color: Colors.white),
                                label: Text('اتصال: $wa2'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _launchExternalUri('tel:$cleanTel1'),
                                icon: const Icon(Icons.call_rounded,
                                    color: Colors.white),
                                label: Text('هاتف: $tel1'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white54),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _launchExternalUri('tel:$cleanTel2'),
                                icon: const Icon(Icons.call_rounded,
                                    color: Colors.white),
                                label: Text('هاتف: $tel2'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white54),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                        },
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 36),

                if (category != null)
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () => onNavigate('/category/${category.id}'),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text('العودة إلى ${category.title}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondaryBrown,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecificationsTable(ProductModel product) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, color: AppColors.primaryGreen),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  SiteContentService.instance.text(
                    'technicalSpecsTitle',
                    AppStrings.technicalSpecs,
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Table(
            border: TableBorder(
              horizontalInside: BorderSide(
                color: AppColors.dividerColor,
                width: 1,
              ),
            ),
            columnWidths: const {
              0: FlexColumnWidth(1.2),
              1: FlexColumnWidth(2.8),
            },
            children: product.specifications.entries.map((entry) {
              return TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textBlack,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

List<String> _collectProductImages(ProductModel product) {
  final result = <String>[];
  if (product.imageUrl.trim().isNotEmpty) {
    result.add(product.imageUrl.trim());
  }
  for (final img in product.galleryImages) {
    final clean = img.trim();
    if (clean.isNotEmpty && !result.contains(clean)) {
      result.add(clean);
    }
  }
  if (result.isEmpty) {
    result.add('assets/images/ac_side.png');
  }
  return result;
}

/// Compact, animated WhatsApp button with subtle elevation and smooth
/// hover, press, and tap micro-interactions.
class _CompactWhatsAppButton extends StatefulWidget {
  final String label;
  final Color baseColor;
  final Color hoverColor;
  final VoidCallback onPressed;

  const _CompactWhatsAppButton({
    required this.label,
    required this.baseColor,
    required this.hoverColor,
    required this.onPressed,
  });

  @override
  State<_CompactWhatsAppButton> createState() => _CompactWhatsAppButtonState();
}

class _CompactWhatsAppButtonState extends State<_CompactWhatsAppButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double scale = _isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0);
    final Color bgColor = _isHovered ? widget.hoverColor : widget.baseColor;

    return AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _isHovered && !_isPressed ? -1.5 : 0.0, 0.0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withAlpha(_isHovered ? 120 : 65),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(_isPressed ? 24 : (_isHovered ? 52 : 34)),
              blurRadius: _isPressed ? 4 : (_isHovered ? 14 : 8),
              offset: Offset(0, _isPressed ? 1 : (_isHovered ? 5 : 3)),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            splashColor: Colors.white.withAlpha(45),
            highlightColor: Colors.white.withAlpha(25),
            onHover: (hovered) => setState(() => _isHovered = hovered),
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.chat_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                    ),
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
