import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/mock_data/factory_data.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/media_share_helper.dart';
import '../../../data/services/site_content_service.dart';
import '../../../data/services/whatsapp_inquiry_helper.dart';
import '../../widgets/compact_whatsapp_button.dart';
import '../../widgets/product_image_view.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/studio_image_viewer.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  final int? initialPhotoNumber;
  final Function(String route) onNavigate;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.initialPhotoNumber,
    required this.onNavigate,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final Map<int, GlobalKey> _photoKeys = <int, GlobalKey>{};
  final Set<int> _activatedPhotoIndices = <int>{0, 1};
  final Set<String> _precachedAssets = <String>{};
  bool _didScrollToInitialPhoto = false;
  bool _activationScheduled = false;

  void _prewarmFastAsset(String rawUrl) {
    if (!mounted) return;
    final fast = AppAssets.fastDisplayAssetFor(rawUrl);
    if (fast.startsWith('assets/') && _precachedAssets.add(fast)) {
      precacheImage(AssetImage(fast), context).catchError((_) {});
    }
  }

  void _seedInitialActivatedIndices() {
    _activatedPhotoIndices.add(0);
    _activatedPhotoIndices.add(1);
    final target = widget.initialPhotoNumber;
    if (target != null && target >= 1) {
      final idx = target - 1;
      if (idx - 1 >= 0) _activatedPhotoIndices.add(idx - 1);
      _activatedPhotoIndices.add(idx);
      _activatedPhotoIndices.add(idx + 1);
    }
  }

  @override
  void initState() {
    super.initState();
    _seedInitialActivatedIndices();
    _loadScopedProductAndVisiblePhotos();
  }

  Future<void> _loadScopedProductAndVisiblePhotos() async {
    await CatalogService.instance.ensureSingleProductLoaded(widget.productId);
    if (!mounted) return;
    final product = CatalogService.instance.getProductById(widget.productId) ??
        FactoryData.getProductById(widget.productId);
    if (product == null) return;
    final images = product.galleryImages.isNotEmpty
        ? product.galleryImages
        : [product.imageUrl];
    // Pre-warm currently visible photos first so above-the-fold paints cleanly
    final initialIndices = _activatedPhotoIndices
        .where((idx) => idx >= 0 && idx < images.length)
        .toList();
    for (final idx in initialIndices) {
      _prewarmFastAsset(images[idx]);
    }
    await Future.wait(
      initialIndices
          .where(
            (idx) =>
                !AppAssets.fastDisplayAssetFor(images[idx])
                    .startsWith('assets/'),
          )
          .map(
            (idx) => CatalogService.instance
                .ensureProductTokenHydrated(product.id, images[idx]),
          ),
    );
    if (!mounted) return;
    // Immediately activate and pre-warm remaining gallery photos so scrolling
    // displays every photo smoothly without waiting for scroll thresholds.
    bool added = false;
    for (int i = 0; i < images.length; i++) {
      if (_activatedPhotoIndices.add(i)) {
        added = true;
      }
      _prewarmFastAsset(images[i]);
    }
    if (added && mounted) {
      setState(() {});
    }
    await Future.wait(
      [for (int i = 0; i < images.length; i++) i]
          .where(
            (i) =>
                !initialIndices.contains(i) &&
                !AppAssets.fastDisplayAssetFor(images[i])
                    .startsWith('assets/'),
          )
          .map(
            (i) => CatalogService.instance
                .ensureProductTokenHydrated(product.id, images[i]),
          ),
    );
  }

  @override
  void didUpdateWidget(covariant ProductDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId ||
        oldWidget.initialPhotoNumber != widget.initialPhotoNumber) {
      _activatedPhotoIndices
        ..clear()
        ..add(0)
        ..add(1);
      _seedInitialActivatedIndices();
      _loadScopedProductAndVisiblePhotos();
      _didScrollToInitialPhoto = false;
      _scheduleInitialPhotoScroll();
    }
  }

  void _scheduleViewportActivation(String productId, List<String> images) {
    if (_activationScheduled) return;
    _activationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _activationScheduled = false;
      if (!mounted) return;
      final viewportH = MediaQuery.sizeOf(context).height;
      for (final idx in _activatedPhotoIndices.toList()) {
        if (idx >= 0 && idx < images.length) {
          _prewarmFastAsset(images[idx]);
          CatalogService.instance
              .ensureProductTokenHydrated(productId, images[idx]);
        }
      }
      bool added = false;
      for (int i = 0; i < images.length; i++) {
        if (_activatedPhotoIndices.contains(i)) continue;
        final ro = _photoKeys[i + 1]?.currentContext?.findRenderObject();
        if (ro is RenderBox && ro.hasSize) {
          final dy = ro.localToGlobal(Offset.zero).dy;
          if (dy <= viewportH + 1400 && dy + ro.size.height >= -500) {
            _activatedPhotoIndices.add(i);
            _prewarmFastAsset(images[i]);
            if (i + 1 < images.length) {
              _prewarmFastAsset(images[i + 1]);
            }
            added = true;
            CatalogService.instance
                .ensureProductTokenHydrated(productId, images[i]);
          }
        }
      }
      if (added && mounted) {
        setState(() {});
      }
    });
  }

  void _scheduleInitialPhotoScroll() {
    final targetPhoto = widget.initialPhotoNumber;
    if (targetPhoto == null || targetPhoto < 1 || _didScrollToInitialPhoto) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _photoKeys[targetPhoto]?.currentContext;
      if (ctx != null) {
        _didScrollToInitialPhoto = true;
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  GlobalKey _keyForPhoto(int photoNumber) =>
      _photoKeys.putIfAbsent(photoNumber, GlobalKey.new);

  @override
  Widget build(BuildContext context) {
    _scheduleInitialPhotoScroll();
    return ListenableBuilder(
      listenable: Listenable.merge([
        CatalogService.instance,
        SiteContentService.instance,
      ]),
      builder: (context, _) {
        final product = CatalogService.instance.getProductById(widget.productId) ??
            FactoryData.getProductById(widget.productId);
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
                    onPressed: () => widget.onNavigate('/'),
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

  Widget _buildBreadcrumbs(CategoryModel? category, ProductModel product) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        TextButton(
          onPressed: () => widget.onNavigate('/'),
          child: Text(
            SiteContentService.instance.text('backToHome', AppStrings.backToHome),
          ),
        ),
        const Text(' / '),
        if (category != null) ...[
          TextButton(
            onPressed: () => widget.onNavigate('/category/${category.id}'),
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
    CategoryModel? category,
    bool isDesktop,
  ) {
    final images = _collectProductImages(product);
    for (final i in _activatedPhotoIndices) {
      if (i >= 0 && i < images.length) {
        CatalogService.instance.ensureProductTokenHydrated(
          product.id,
          images[i],
        );
      }
    }
    _scheduleViewportActivation(product.id, images);

    final whatsappMsg = Uri.encodeComponent(
      'السلام عليكم ورحمة الله وبركاته، أود الاستفسار وطلب ${product.name} من الصديق الصيفي.',
    );

    return NotificationListener<ScrollNotification>(
      onNotification: (_) {
        _scheduleViewportActivation(product.id, images);
        return false;
      },
      child: SingleChildScrollView(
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
                          Column(
                            key: _keyForPhoto(i + 1),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  CatalogService.instance
                                      .ensureProductMediaHydrated(product.id);
                                  openStudioImageViewer(
                                    context,
                                    images: images,
                                    initialIndex: i,
                                  );
                                },
                                child: _activatedPhotoIndices.contains(i)
                                    ? ProductImageView(
                                        imageUrl: images[i],
                                        fastPlaceholderUrl:
                                            AppAssets.fastDisplayAssetFor(
                                          images[i],
                                        ),
                                        upgradeToOriginal: false,
                                        width: double.infinity,
                                        fit: BoxFit.fitWidth,
                                      )
                                    : Container(
                                        height: isDesktop ? 520 : 340,
                                        width: double.infinity,
                                        color: const Color(0xFFF6FAF7),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.image_outlined,
                                          size: 32,
                                          color: AppColors.primaryGreen
                                              .withAlpha(110),
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 10),
                              Center(
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    CompactWhatsAppButton(
                                      label: 'استفسر عبر واتساب',
                                      onPressed: () {
                                        final waPhone = SiteContentService
                                            .instance
                                            .nonEmptyText(
                                          'whatsappPrimary',
                                          WhatsAppInquiryHelper
                                              .defaultSalesPhone,
                                        );
                                        final sub = CatalogService.instance
                                            .getSubcategoryById(
                                          product.subcategoryId,
                                        );
                                        final waUrl = WhatsAppInquiryHelper
                                            .buildWhatsAppUri(
                                          phone: waPhone,
                                          product: product,
                                          imageUrl: images[i],
                                          imageIndex: i,
                                          category: category,
                                          subcategory: sub,
                                        );
                                        _launchExternalUri(waUrl);
                                      },
                                    ),
                                    if (MediaShareHelper.supportsFileShare())
                                      CompactWhatsAppButton(
                                        label: 'مشاركة الصورة والرسالة',
                                        baseColor: const Color(0xFF0F766E),
                                        hoverColor: const Color(0xFF149187),
                                        onPressed: () async {
                                          final sub = CatalogService.instance
                                              .getSubcategoryById(
                                            product.subcategoryId,
                                          );
                                          final msg = WhatsAppInquiryHelper
                                              .buildInquiryMessage(
                                            product: product,
                                            imageUrl: images[i],
                                            imageIndex: i,
                                            category: category,
                                            subcategory: sub,
                                          );
                                          final directUrl = WhatsAppInquiryHelper
                                              .resolveDirectImageUrl(
                                            images[i],
                                            productId: product.id,
                                            imageIndex: i,
                                          );
                                          final shared = await MediaShareHelper
                                              .shareImageWithText(
                                            imageUrl: images[i].startsWith(
                                                    'data:image')
                                                ? images[i]
                                                : directUrl,
                                            text: msg,
                                            title: WhatsAppInquiryHelper
                                                .resolveProductTitle(
                                              product: product,
                                              subcategory: sub,
                                            ),
                                            fallbackFileName:
                                                '${product.id}_photo_${i + 1}',
                                          );
                                          if (!shared) {
                                            final waPhone = SiteContentService
                                                .instance
                                                .nonEmptyText(
                                              'whatsappPrimary',
                                              WhatsAppInquiryHelper
                                                  .defaultSalesPhone,
                                            );
                                            _launchExternalUri(
                                              WhatsAppInquiryHelper
                                                  .buildWhatsAppUri(
                                                phone: waPhone,
                                                product: product,
                                                imageUrl: images[i],
                                                imageIndex: i,
                                                category: category,
                                                subcategory: sub,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (i < images.length - 1) const SizedBox(height: 20),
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
                              CompactWhatsAppButton(
                                label: 'واتساب: $wa1',
                                baseColor: const Color(0xFF25D366),
                                hoverColor: const Color(0xFF2BE06F),
                                onPressed: () => _launchExternalUri(
                                  'https://wa.me/967$cleanWa1?text=$whatsappMsg',
                                ),
                              ),
                              CompactWhatsAppButton(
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
                      onPressed: () =>
                          widget.onNavigate('/category/${category.id}'),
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
