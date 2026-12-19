import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/mock_data/factory_data.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../widgets/product_image_view.dart';
import '../../widgets/responsive_layout.dart';

class CategoryScreen extends StatelessWidget {
  final String categoryId;
  final Function(String route) onNavigate;

  const CategoryScreen({
    super.key,
    required this.categoryId,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CatalogService.instance,
      builder: (context, _) {
        final category = CatalogService.instance.getCategoryById(categoryId) ??
            FactoryData.getCategoryById(categoryId);
        final isDesktop = ResponsiveLayout.isDesktop(context);

        if (category == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(60.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      size: 64, color: AppColors.secondaryBrown),
                  const SizedBox(height: 16),
                  const Text(
                    'القسم غير موجود أو قيد التحديث',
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

        // Isolate products strictly belonging to this category
        final products =
            CatalogService.instance.getProductsByCategory(categoryId);

        return _buildContent(context, category, products, isDesktop);
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    dynamic category,
    List<ProductModel> products,
    bool isDesktop,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Banner Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 64.0 : 20.0,
              vertical: 40.0,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryGreenSurface,
                  Colors.white,
                ],
              ),
              border: const Border(
                bottom: BorderSide(color: AppColors.borderLight),
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Breadcrumbs & Back Button
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        TextButton.icon(
                          onPressed: () => onNavigate('/'),
                          icon: const Icon(Icons.arrow_forward_rounded,
                              size: 16, color: AppColors.primaryGreen),
                          label: const Text(
                            AppStrings.backToHome,
                            style: TextStyle(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Text(' / ',
                            style: TextStyle(color: AppColors.textMuted)),
                        const Text(
                          AppStrings.navCategories,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        const Text(' / ',
                            style: TextStyle(color: AppColors.textMuted)),
                        Text(
                          category.title,
                          style: const TextStyle(
                            color: AppColors.textBlack,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Title & Description
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.title,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textBlack,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                category.description,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textMuted,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isDesktop && category.badge.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryBrown,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              category.badge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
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

          const SizedBox(height: 48),

          // Products List Section
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 64.0 : 20.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (categoryId == 'air_conditioners')
                      const Center(
                        child: Text(
                          'اقسام المكيفات بالاحجام المختلفة',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textBlack,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            Text(
                              'منتجات القسم (${products.length})',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textBlack,
                              ),
                            ),
                            Text(
                              'عرض جميع منتجات ${category.title}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Products Grid (Equal-height rows with natural content sizing)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = 3;
                        if (constraints.maxWidth < 680) {
                          crossAxisCount = 1;
                        } else if (constraints.maxWidth < 1050) {
                          crossAxisCount = 2;
                        }

                        final rows = <Widget>[];
                        for (int i = 0;
                            i < products.length;
                            i += crossAxisCount) {
                          final rowItems = products
                              .skip(i)
                              .take(crossAxisCount)
                              .toList();
                          rows.add(
                            Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: crossAxisCount == 1
                                  ? _buildProductCard(context, rowItems.first)
                                  : IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (int j = 0;
                                              j < crossAxisCount;
                                              j++) ...[
                                            Expanded(
                                              child: j < rowItems.length
                                                  ? _buildProductCard(
                                                      context,
                                                      rowItems[j],
                                                      fillRowHeight: true,
                                                    )
                                                  : const SizedBox.shrink(),
                                            ),
                                            if (j < crossAxisCount - 1)
                                              const SizedBox(width: 24),
                                          ],
                                        ],
                                      ),
                                    ),
                            ),
                          );
                        }

                        return Column(children: rows);
                      },
                    ),

                    const SizedBox(height: 60),

                    // Back button at bottom
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: () => onNavigate('/'),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('العودة إلى الصفحة الرئيسية'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 18,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    ProductModel product, {
    bool fillRowHeight = false,
  }) {
    final bool isThulthClay = product.id == 'ac_thulth_clay';
    final bool isThulthMusallah = product.id == 'ac_thulth_musallah';
    final String cardTitle = isThulthClay ? 'مكيف ثلث جدار طين' : product.name;
    final String cardDescription = isThulthClay
        ? 'مكيف صحراوي بحجم ثلث، مناسب لجدار الطين ويوفر تبريدًا قويًا للمساحات الواسعة.'
        : (isThulthMusallah
            ? 'مكيف صحراوي بحجم ثلث، مناسب لجدار المسلح والبلك ويوفر تبريدًا قويًا للمساحات الواسعة.'
            : (product.shortDescription.trim().isNotEmpty
                ? product.shortDescription.trim()
                : product.detailedDescription.trim()));
    final List<String> cardHighlights = isThulthClay
        ? const [
            'مناسب للتركيب على جدار طين',
            'دفع هواء قوي وتبريد فعّال',
            'صناعة محلية بجودة موثوقة',
          ]
        : (isThulthMusallah
            ? const [
                'مناسب للتركيب على جدار مسلح أو بلك',
                'دفع هواء قوي وتبريد فعّال',
                'صناعة محلية بجودة موثوقة',
              ]
            : (product.specifications.isNotEmpty
                ? product.specifications.entries
                    .take(3)
                    .map((e) => '${e.key}: ${e.value}')
                    .toList()
                : [
                    if (product.badge.trim().isNotEmpty) product.badge.trim(),
                    if (product.code.trim().isNotEmpty)
                      'رمز المنتج: ${product.code.trim()}',
                  ]));

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onNavigate('/product/${product.id}'),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFF0F8F3),
                  border: Border(
                    bottom: BorderSide(color: AppColors.borderLight),
                  ),
                ),
                child: Text(
                  cardTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ),

              // Main Image as-is (Thulth Clay template across all products)
              ProductImageView(
                imageUrl: product.imageUrl,
                width: double.infinity,
                fit: BoxFit.fitWidth,
                placeholder: Container(
                  height: 240,
                  color: AppColors.backgroundSoft,
                  child: const Icon(
                    Icons.precision_manufacturing_rounded,
                    size: 48,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Highlight Description & Checkmarks under main image
              if (cardDescription.isNotEmpty || cardHighlights.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (cardDescription.isNotEmpty)
                        Text(
                          cardDescription,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textBlack,
                            height: 1.6,
                          ),
                        ),
                      if (cardDescription.isNotEmpty &&
                          cardHighlights.isNotEmpty)
                        const SizedBox(height: 10),
                      ...cardHighlights.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                size: 17,
                                color: AppColors.primaryGreen,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (fillRowHeight) const Spacer(),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => onNavigate('/product/${product.id}'),
                    icon: const Icon(Icons.photo_library_outlined, size: 16),
                    label: const Text(
                      'عرض كافة صور المنتج او الاستفسار',
                      style: TextStyle(fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreenSurface,
                      foregroundColor: AppColors.primaryGreen,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(
                        color: AppColors.primaryGreen,
                        width: 1,
                      ),
                    ),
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
