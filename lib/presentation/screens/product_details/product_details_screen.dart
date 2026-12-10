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

        return _buildDetailsBody(context, product, category, isDesktop);
      },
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
                Row(
                  children: [
                    TextButton(
                      onPressed: () => onNavigate('/'),
                      child: const Text(AppStrings.backToHome),
                    ),
                    const Text(' / '),
                    if (category != null) ...[
                      TextButton(
                        onPressed: () =>
                            onNavigate('/category/${category.id}'),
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
                ),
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
                              child: _buildProductImage(product),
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
                            _buildProductImage(product),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(ProductModel product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 380,
        width: double.infinity,
        color: AppColors.backgroundSoft,
        child: ProductImageView(
          imageUrl: product.imageUrl,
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
                final uri = Uri.parse('https://wa.me/966500000000?text=$message');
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
              Text(
                AppStrings.technicalSpecs,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textBlack,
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
