import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/mock_data/factory_data.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../widgets/product_image_view.dart';
import '../../widgets/responsive_layout.dart';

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
      listenable: CatalogService.instance,
      builder: (context, _) {
        final product = CatalogService.instance.getProductById(productId) ??
            FactoryData.getProductById(productId);
        final isDesktop = ResponsiveLayout.isDesktop(context);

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
                  const Text(
                    'المنتج غير موجود',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => onNavigate('/'),
                    child: const Text(AppStrings.backToHome),
                  ),
                ],
              ),
            ),
          );
        }

        final category =
            CatalogService.instance.getCategoryById(product.categoryId) ??
                FactoryData.getCategoryById(product.categoryId);

        final bool isVerticalGalleryOnly =
            product.shortDescription.trim().isEmpty &&
                product.detailedDescription.trim().isEmpty &&
                product.specifications.isEmpty &&
                product.galleryImages.isNotEmpty;

        if (isVerticalGalleryOnly) {
          return _buildVerticalGalleryBody(
            context,
            product,
            category,
            isDesktop,
          );
        }

        return _buildDetailsBody(context, product, category, isDesktop);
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
          child: const Text(AppStrings.backToHome),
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

                // Vertical 1:1 Image Stack (exact numbered order, top to bottom)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 740),
                    child: Column(
                      children: [
                        for (int i = 0; i < images.length; i++) ...[
                          AspectRatio(
                            aspectRatio: 1.0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.borderLight),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(12),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () =>
                                    _openImageZoomDialog(context, images[i]),
                                child: ProductImageView(
                                  imageUrl: images[i],
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          if (i < images.length - 1) const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 36),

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.support_agent_rounded,
                                  color: Colors.white, size: 26),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'للاستفسار والطلب المباشر',
                                  style: TextStyle(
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
                            'للاستفسار عن السعر والتفاصيل أو طلب ${product.name}، تواصل معنا مباشرة عبر الواتساب أو بالاتصال بالأرقام التالية:',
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
                              ElevatedButton.icon(
                                onPressed: () => _launchExternalUri(
                                  'https://wa.me/967777416219?text=$whatsappMsg',
                                ),
                                icon: const Icon(Icons.chat_rounded,
                                    color: Colors.white),
                                label: const Text('واتساب: 777416219'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF25D366),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => _launchExternalUri(
                                  'https://wa.me/967780461000?text=$whatsappMsg',
                                ),
                                icon: const Icon(Icons.chat_rounded,
                                    color: Colors.white),
                                label: const Text('واتساب: 780461000'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF128C7E),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _launchExternalUri('tel:777416219'),
                                icon: const Icon(Icons.phone_rounded,
                                    color: Colors.white),
                                label: const Text('اتصال: 777416219'),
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
                                    _launchExternalUri('tel:780461000'),
                                icon: const Icon(Icons.phone_rounded,
                                    color: Colors.white),
                                label: const Text('اتصال: 780461000'),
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
                                    _launchExternalUri('tel:05416219'),
                                icon: const Icon(Icons.call_rounded,
                                    color: Colors.white),
                                label: const Text('هاتف: 05 416219'),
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
                                    _launchExternalUri('tel:05461000'),
                                icon: const Icon(Icons.call_rounded,
                                    color: Colors.white),
                                label: const Text('هاتف: 05 461000'),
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

  Widget _buildDetailsBody(
    BuildContext context,
    ProductModel product,
    dynamic category,
    bool isDesktop,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 64.0 : 20.0,
          vertical: 40.0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Breadcrumbs
                _buildBreadcrumbs(category, product),
                const SizedBox(height: 24),

                // Main Details Card
                Container(
                  padding: EdgeInsets.all(isDesktop ? 36.0 : 20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _ProductGalleryViewer(product: product),
                            ),
                            const SizedBox(width: 48),
                            Expanded(
                              flex: 6,
                              child: _buildProductInfo(context, product),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _ProductGalleryViewer(product: product),
                            const SizedBox(height: 28),
                            _buildProductInfo(context, product),
                          ],
                        ),
                ),

                const SizedBox(height: 48),

                // Technical Specs Table Section
                _buildSpecificationsTable(product),

                const SizedBox(height: 60),

                // Bottom Navigation Buttons
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (category != null)
                        ElevatedButton.icon(
                          onPressed: () =>
                              onNavigate('/category/${category.id}'),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text('العودة إلى ${category.title}'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondaryBrown,
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigate('/contact'),
                        icon: const Icon(Icons.chat_bubble_outline_rounded),
                        label: const Text('استفسار وتواصل بخصوص المنتج'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context, ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Code Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryGreenSurface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.primaryGreen.withAlpha(60)),
          ),
          child: Text(
            '${AppStrings.productCode}${product.code}',
            style: const TextStyle(
              color: AppColors.primaryGreen,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Product Name
        Text(
          product.name,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: AppColors.textBlack,
          ),
        ),
        const SizedBox(height: 12),

        // Short Description
        Text(
          product.shortDescription,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.secondaryBrown,
          ),
        ),
        const SizedBox(height: 16),

        // Detailed Description
        Text(
          product.detailedDescription,
          style: const TextStyle(
            fontSize: 14.5,
            color: AppColors.textDark,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 28),

        // Actions
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                final message = Uri.encodeComponent(
                  'السلام عليكم ورحمة الله، أود الاستفسار عن منتج: ${product.name} (رمز المنتج: ${product.code})',
                );
                final uri = Uri.parse('https://wa.me/967777416219?text=$message');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.chat_rounded, color: Colors.white),
              label: const Text('طلب عرض سعر عبر WhatsApp'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => onNavigate('/contact'),
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('طلب عبر الموقع'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('جاري تجهيز الكتالوج والمواصفات الفنية للتحميل...'),
                    backgroundColor: AppColors.primaryGreen,
                  ),
                );
              },
              icon: const Icon(Icons.file_download_rounded),
              label: const Text(AppStrings.downloadSpecs),
            ),
          ],
        ),
      ],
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
            children: const [
              Icon(Icons.tune_rounded, color: AppColors.primaryGreen),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.technicalSpecs,
                  style: TextStyle(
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

void _openImageZoomDialog(BuildContext context, String imageUrl) {
  showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (ctx) {
      final size = MediaQuery.of(ctx).size;
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: Colors.white,
                width: (size.width * 0.94).clamp(280.0, 1120.0),
                height: (size.height * 0.88).clamp(280.0, 960.0),
                padding: const EdgeInsets.all(6),
                child: ProductImageView(
                  imageUrl: imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black.withAlpha(190),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ProductGalleryViewer extends StatefulWidget {
  final ProductModel product;

  const _ProductGalleryViewer({required this.product});

  @override
  State<_ProductGalleryViewer> createState() => _ProductGalleryViewerState();
}

class _ProductGalleryViewerState extends State<_ProductGalleryViewer> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = _collectProductImages(widget.product);
    final activeIndex =
        _selectedIndex < images.length ? _selectedIndex : 0;
    final activeImage = images[activeIndex];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _openImageZoomDialog(context, activeImage),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 390,
              width: double.infinity,
              color: const Color(0xFFF6FAF7),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: ProductImageView(
                      imageUrl: activeImage,
                      fit: BoxFit.contain,
                      placeholder: const Center(
                        child: Icon(
                          Icons.precision_manufacturing_rounded,
                          size: 80,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(165),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.zoom_in_rounded,
                              color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'اضغط للتكبير',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final isSelected = index == activeIndex;
                return InkWell(
                  onTap: () => setState(() => _selectedIndex = index),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 76,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6FAF7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryGreen
                            : AppColors.borderLight,
                        width: isSelected ? 2.2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: ProductImageView(
                        imageUrl: images[index],
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
