import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/site_content_service.dart';
import '../../widgets/glass_category_card.dart';
import '../../widgets/interactive_hero_logo.dart';
import '../../widgets/palm_story_section.dart';
import '../../widgets/product_image_view.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/stat_badge.dart';

class HomeScreen extends StatefulWidget {
  final Function(String route) onNavigate;
  final ScrollController? scrollController;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    this.scrollController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _categoryScrollController = ScrollController();
  int _activeScrollCardIndex = 0;
  double _currentCardStride = 370.0;

  @override
  void initState() {
    super.initState();
    _categoryScrollController.addListener(_onCategoryScroll);
  }

  void _onCategoryScroll() {
    if (!_categoryScrollController.hasClients) return;
    final total = CatalogService.instance.visibleCategories.length;
    if (total == 0) return;

    final offset = _categoryScrollController.offset;
    final viewport = _categoryScrollController.position.viewportDimension;
    final centerPos = offset + (viewport * 0.35);
    final idx = (centerPos / _currentCardStride).floor().clamp(0, total - 1);
    if (idx != _activeScrollCardIndex) {
      setState(() => _activeScrollCardIndex = idx);
    }
  }

  void _scrollHorizontal(bool forward) {
    if (!_categoryScrollController.hasClients) return;
    const double step = 800.0;
    final double target = forward
        ? (_categoryScrollController.offset + step)
        : (_categoryScrollController.offset - step);

    _categoryScrollController.animateTo(
      target.clamp(0.0, _categoryScrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _categoryScrollController.removeListener(_onCategoryScroll);
    _categoryScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        CatalogService.instance,
        SiteContentService.instance,
      ]),
      builder: (context, _) {
        final content = SiteContentService.instance;
        final announcement = content.text('homeAnnouncement').trim();
        final promoBanner = content.media('homePromoBannerImage');

        return Column(
          children: [
            if (announcement.isNotEmpty) _buildAnnouncementBar(announcement),
            if (promoBanner.url.trim().isNotEmpty)
              _buildPromoBannerImage(promoBanner.url, promoBanner.alt, isDesktop),

            // 1. HERO SECTION: CENTERED TRANSPARENT LOGO (NO TEXT BESIDE IT)
            _buildHeroSection(context, isDesktop),

            const SizedBox(height: 10),

            // 2. MAIN PRODUCT CATEGORIES (HORIZONTAL RTL SCROLLING - LIVE SYNCED)
            _buildHorizontalCategoriesSection(context, isDesktop, isTablet),

            const SizedBox(height: 60),

            // 3. TRUST BADGES STRIP
            _buildTrustBadgesSection(context, isDesktop),

            const SizedBox(height: 60),

            // 4. PALM STORY & HERITAGE SECTION (INLINE ON HOME)
            PalmStorySection(isDesktop: isDesktop),

            const SizedBox(height: 60),

            // 5. CALL TO ACTION BANNER
            _buildCtaBanner(context, isDesktop),

            const SizedBox(height: 60),
          ],
        );
      },
    );
  }

  Widget _buildAnnouncementBar(String announcement) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      color: AppColors.primaryGreenDark,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.campaign_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              announcement,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBannerImage(String url, String alt, bool isDesktop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 64.0 : 16.0,
        16,
        isDesktop ? 64.0 : 16.0,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240, maxHeight: 280),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Semantics(
              label: alt,
              child: ProductImageView(
                imageUrl: AppAssets.fastDisplayAssetFor(url),
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 1. Hero Section: Powerful Interactive 3D Transparent Logo
  Widget _buildHeroSection(BuildContext context, bool isDesktop) {
    final heroLogo = SiteContentService.instance.media('heroLogo');
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64.0 : 20.0,
        vertical: isDesktop ? 28.0 : 16.0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Semantics(
            label: heroLogo.alt,
            child: InteractiveHeroLogo(
              logoPath: AppAssets.previewAssetFor(
                heroLogo.url.isNotEmpty ? heroLogo.url : AppAssets.logo,
              ),
              isDesktop: isDesktop,
            ),
          ),
        ),
      ),
    );
  }

  // 2. Horizontal Categories Section (عرض زجاجي رمادي مائل للأبيض مع تفاعل وبروز وتجاوب كامل مع تدوير الجوال)
  Widget _buildHorizontalCategoriesSection(
      BuildContext context, bool isDesktop, bool isTablet) {
    final categories = CatalogService.instance.visibleCategories;
    final content = SiteContentService.instance;
    final screenSize = MediaQuery.sizeOf(context);
    final bool isShortLandscape =
        screenSize.width > screenSize.height && screenSize.height < 540;

    final double cardWidth = isShortLandscape
        ? (screenSize.width - 48.0).clamp(420.0, 620.0)
        : (isDesktop
            ? 780.0
            : (isTablet
                ? (screenSize.width * 0.80).clamp(520.0, 660.0)
                : (screenSize.width - 40.0).clamp(290.0, 390.0)));

    final double cardHeight = isShortLandscape
        ? (screenSize.height * 0.78).clamp(270.0, 350.0)
        : (isDesktop
            ? 440.0
            : (isTablet
                ? (screenSize.height * 0.56).clamp(360.0, 440.0)
                : (screenSize.height * 0.60).clamp(390.0, 490.0)));

    final double listHeight = cardHeight + 38.0;
    final double cardSpacing = (isDesktop && !isShortLandscape) ? 30.0 : 20.0;
    _currentCardStride = cardWidth + cardSpacing;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        // خلفية القسم الخارجية خضراء فاتحة ناعمة لإبراز التأثير الزجاجي للبطاقات (خارج إطار البطاقة)
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFE8F6EE),
            Color(0xFFD2ECDD),
            Color(0xFFE2F4EA),
          ],
        ),
      ),
      child: Stack(
        children: [
          // إضاءات خضراء فاتحة ناعمة في الخلفية لزيادة وضوح عمق البلور والزجاج عند التمرير
          Positioned(
            top: -40,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryGreenLight.withAlpha(55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -40,
            child: IgnorePointer(
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryGreen.withAlpha(45),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 48.0 : 16.0,
              vertical: isShortLandscape ? 26.0 : 48.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1300),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              // Section Header with Title and Horizontal Scroll Navigation Buttons
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withAlpha(22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primaryGreen.withAlpha(80),
                            ),
                          ),
                          child: Text(
                            content.text(
                              'homeCategoriesBadge',
                              'خطوط الإنتاج والتصنيع',
                            ),
                            style: const TextStyle(
                              color: AppColors.primaryGreenDark,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          content.text(
                            'homeCategoriesTitle',
                            AppStrings.categoriesSectionTitle,
                          ),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          content.text(
                            'homeCategoriesSubtitle',
                            AppStrings.categoriesSectionSubtitle,
                          ),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Horizontal Scroll Navigation Buttons (RTL)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(12),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Scroll Right (Previous in RTL)
                        IconButton(
                          onPressed: () => _scrollHorizontal(false),
                          icon: const Icon(Icons.arrow_forward_ios_rounded,
                              size: 15),
                          color: const Color(0xFF1E293B),
                          tooltip: 'التمرير لليمين',
                        ),
                        Container(
                          width: 1,
                          height: 18,
                          color: const Color(0xFFE2E8F0),
                        ),
                        // Scroll Left (Next in RTL)
                        IconButton(
                          onPressed: () => _scrollHorizontal(true),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              size: 15),
                          color: AppColors.primaryGreen,
                          tooltip: 'التمرير لليسار',
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // THE HORIZONTAL LIST (مستطيل زجاجي ذو توهج خلفي أسود و3 صور جهة اليمين ووصف يسار)
              SizedBox(
                height: listHeight,
                child: ListView.builder(
                  controller: _categoryScrollController,
                  scrollDirection: Axis.horizontal,
                  cacheExtent: 120,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return Padding(
                      padding: EdgeInsets.only(left: cardSpacing),
                      child: GlassCategoryCard(
                        category: cat,
                        width: cardWidth,
                        height: cardHeight,
                        isActive: (!isDesktop || isShortLandscape) &&
                            index == _activeScrollCardIndex,
                        onTap: () =>
                            widget.onNavigate('/category/${cat.id}'),
                      ),
                    );
                  },
                ),
              ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Trust Badges Section
  Widget _buildTrustBadgesSection(BuildContext context, bool isDesktop) {
    final content = SiteContentService.instance;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64.0 : 20.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              _buildStatItem(
                context,
                isDesktop,
                Icons.verified_rounded,
                content.text('homeStat1Title', 'مطابقة المواصفات'),
                content.text(
                  'homeStat1Desc',
                  'تصنيع مطابق للمقاييس الهندسية المعتمدة',
                ),
              ),
              _buildStatItem(
                context,
                isDesktop,
                Icons.precision_manufacturing_rounded,
                content.text('homeStat2Title', 'طاقة إنتاجية كبرى'),
                content.text(
                  'homeStat2Desc',
                  'خطوط إنتاج متقدمة لتلبية كبرى المشاريع',
                ),
              ),
              _buildStatItem(
                context,
                isDesktop,
                Icons.security_rounded,
                content.text('homeStat3Title', 'ضمان شامل'),
                content.text(
                  'homeStat3Desc',
                  'ضمان حقيقي وقطع غيار أصلية متوفرة دائماً',
                ),
              ),
              _buildStatItem(
                context,
                isDesktop,
                Icons.support_agent_rounded,
                content.text('homeStat4Title', 'دعم وصيانة احترافية'),
                content.text(
                  'homeStat4Desc',
                  'فريق هندسي متخصص للمساندة والمتابعة',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    bool isDesktop,
    IconData icon,
    String title,
    String desc,
  ) {
    final width =
        isDesktop ? 280.0 : (MediaQuery.of(context).size.width - 60) / 2;
    return SizedBox(
      width: width > 260 ? width : double.infinity,
      child: StatBadge(
        icon: icon,
        title: title,
        description: desc,
      ),
    );
  }

  // 5. Call to Action Banner
  Widget _buildCtaBanner(BuildContext context, bool isDesktop) {
    final content = SiteContentService.instance;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64.0 : 20.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 48.0 : 24.0,
              vertical: 40.0,
            ),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withAlpha(60),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.text(
                          'homeCtaTitle',
                          'هل لديك مشروع أو استفسار عن مواصفات المنتجات؟',
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        content.text(
                          'homeCtaSubtitle',
                          'تواصل مباشرة مع فريق المبيعات والمشاريع للحصول على أفضل عروض الأسعار والحلول المناسبة.',
                        ),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDesktop) const SizedBox(width: 32),
                if (isDesktop)
                  ElevatedButton(
                    onPressed: () => widget.onNavigate('/contact'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 18,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      content.text('homeCtaButton', 'تواصل معنا الآن'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


