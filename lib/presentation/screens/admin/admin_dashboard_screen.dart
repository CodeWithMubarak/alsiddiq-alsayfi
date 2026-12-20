import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/admin_auth_service.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/image_upload_helper.dart';
import '../../widgets/product_image_view.dart';
import '../../widgets/responsive_layout.dart';
import 'admin_login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Function(String route) onNavigate;
  final bool isStandalone;

  const AdminDashboardScreen({
    super.key,
    required this.onNavigate,
    this.isStandalone = false,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CatalogService _catalog = CatalogService.instance;

  String _searchQuery = '';
  String? _selectedCategoryFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _catalog.addListener(_onCatalogChanged);
  }

  @override
  void dispose() {
    _catalog.removeListener(_onCatalogChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onCatalogChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AdminAuthService.instance,
      builder: (context, _) {
        if (!AdminAuthService.instance.isAuthorized) {
          return AdminLoginScreen(
            onOpenStorefront: () => widget.onNavigate('/'),
          );
        }

        final isDesktop = ResponsiveLayout.isDesktop(context);

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6F9),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 48.0 : 16.0,
              vertical: 24.0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1300),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Top Header Bar
                    _buildHeader(context, isDesktop),

                    const SizedBox(height: 24),

                    // 2. Overview Stats Cards
                    _buildStatsGrid(context, isDesktop),

                    const SizedBox(height: 32),

                    // 3. Tabs Navigation
                    _buildTabBar(),

                    const SizedBox(height: 24),

                    // 4. Tab Content
                    AnimatedBuilder(
                      animation: _tabController,
                      builder: (context, _) {
                        return _tabController.index == 0
                            ? _buildCategoriesSection(isDesktop)
                            : _buildProductsSection(isDesktop);
                      },
                    ),

                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // --- 1. Top Header ---
  Widget _buildHeader(BuildContext context, bool isDesktop) {
    final titleSection = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryGreen.withAlpha(25),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.admin_panel_settings_rounded,
            color: AppColors.primaryGreen,
            size: 30,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'لوحة تحكم المدير',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'إدارة الأقسام والمنتجات الأساسية والفرعية - الصديق الصيفي',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final actionButtons = Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        OutlinedButton.icon(
          onPressed: () => _confirmResetDefaults(context),
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('استعادة الافتراضي'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF64748B),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => widget.onNavigate('/'),
          icon: const Icon(Icons.storefront_rounded, size: 18),
          label: Text(
            widget.isStandalone ? 'معاينة الموقع الرسمي' : 'العودة للمتجر',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => AdminAuthService.instance.signOut(),
          icon: const Icon(Icons.logout_rounded, size: 17),
          label: const Text('تسجيل الخروج'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: const BorderSide(color: Color(0xFFFCA5A5)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isDesktop
          ? Row(
              children: [
                Expanded(child: titleSection),
                const SizedBox(width: 16),
                actionButtons,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleSection,
                const SizedBox(height: 16),
                actionButtons,
              ],
            ),
    );
  }

  // --- 2. Stats Grid ---
  Widget _buildStatsGrid(BuildContext context, bool isDesktop) {
    final categories = _catalog.categories;
    final products = _catalog.products;
    final featuredCount = products.where((p) => p.isFeatured).length;

    final cards = [
      _buildStatCard(
        title: 'إجمالي الأقسام الرئيسية',
        value: '${categories.length}',
        icon: Icons.category_rounded,
        color: const Color(0xFF059669),
        bgAlpha: 20,
      ),
      _buildStatCard(
        title: 'إجمالي المنتجات',
        value: '${products.length}',
        icon: Icons.inventory_2_rounded,
        color: const Color(0xFF2563EB),
        bgAlpha: 20,
      ),
      _buildStatCard(
        title: 'المنتجات المميزة',
        value: '$featuredCount',
        icon: Icons.star_rounded,
        color: const Color(0xFFD97706),
        bgAlpha: 20,
      ),
    ];

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 16),
          Expanded(child: cards[1]),
          const SizedBox(width: 16),
          Expanded(child: cards[2]),
        ],
      );
    }

    return Column(
      children: [
        cards[0],
        const SizedBox(height: 12),
        cards[1],
        const SizedBox(height: 12),
        cards[2],
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required int bgAlpha,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(bgAlpha),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Tab Bar ---
  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primaryGreen,
        unselectedLabelColor: const Color(0xFF64748B),
        indicatorColor: AppColors.primaryGreen,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        tabs: const [
          Tab(
            icon: Icon(Icons.view_quilt_rounded),
            text: 'الأقسام الرئيسية',
          ),
          Tab(
            icon: Icon(Icons.inventory_rounded),
            text: 'إدارة المنتجات',
          ),
        ],
      ),
    );
  }

  // --- 4. Categories Section ---
  Widget _buildCategoriesSection(bool isDesktop) {
    final categories = _catalog.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Text(
              'قائمة الأقسام الرئيسية (${categories.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _openCategoryDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إضافة قسم رئيسي جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final cat = categories[index];
            final prodCount = _catalog.getProductsByCategory(cat.id).length;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  // Category Thumbnail
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 70,
                      height: 70,
                      color: const Color(0xFFF1F5F9),
                      child: ProductImageView(
                        imageUrl: cat.imageUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Category Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              cat.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            if (cat.badge.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGreen.withAlpha(20),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  cat.badge,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primaryGreenDark,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cat.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'المعرف: ${cat.id}  •  عدد المنتجات: $prodCount',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _openCategoryDialog(context, category: cat),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        color: const Color(0xFF2563EB),
                        tooltip: 'تعديل القسم',
                      ),
                      IconButton(
                        onPressed: () => _confirmDeleteCategory(context, cat),
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        color: const Color(0xFFDC2626),
                        tooltip: 'حذف القسم',
                      ),
                      IconButton(
                        onPressed: () => widget.onNavigate('/category/${cat.id}'),
                        icon: const Icon(Icons.open_in_new_rounded, size: 20),
                        color: const Color(0xFF059669),
                        tooltip: 'عرض في المتجر',
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // --- 5. Products Section ---
  Widget _buildProductsSection(bool isDesktop) {
    var products = _catalog.products;

    if (_selectedCategoryFilter != null && _selectedCategoryFilter!.isNotEmpty) {
      products = products.where((p) => p.categoryId == _selectedCategoryFilter).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      products = products
          .where((p) => p.name.toLowerCase().contains(q) || p.code.toLowerCase().contains(q))
          .toList();
    }

    final categories = _catalog.categories;

    final searchField = TextField(
      decoration: InputDecoration(
        hintText: 'البحث عن منتج بالاسم أو الكود...',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
      ),
      onChanged: (val) => setState(() => _searchQuery = val),
    );

    final filterDropdown = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _selectedCategoryFilter,
          hint: const Text('جميع الأقسام'),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('جميع الأقسام'),
            ),
            ...categories.map((c) => DropdownMenuItem(
                  value: c.id,
                  child: Text(c.title),
                )),
          ],
          onChanged: (val) => setState(() => _selectedCategoryFilter = val),
        ),
      ),
    );

    final addProductBtn = ElevatedButton.icon(
      onPressed: () => _openProductDialog(context),
      icon: const Icon(Icons.add_rounded, size: 18),
      label: const Text('إضافة منتج جديد'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls bar: Responsive for Desktop & Mobile
        if (isDesktop)
          Row(
            children: [
              Expanded(flex: 4, child: searchField),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: filterDropdown),
              const SizedBox(width: 12),
              addProductBtn,
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              searchField,
              const SizedBox(height: 10),
              filterDropdown,
              const SizedBox(height: 10),
              addProductBtn,
            ],
          ),

        const SizedBox(height: 20),

        Text(
          'المنتجات المعروضة (${products.length})',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),

        const SizedBox(height: 12),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final prod = products[index];
            final cat = _catalog.getCategoryById(prod.categoryId);

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  // Product Thumbnail
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 70,
                      height: 70,
                      color: const Color(0xFFF1F5F9),
                      child: ProductImageView(
                        imageUrl: prod.imageUrl,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Product Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              prod.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            if (prod.badge.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2563EB).withAlpha(15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  prod.badge,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF2563EB),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            if (prod.isFeatured)
                              const Icon(Icons.star_rounded,
                                  size: 16, color: Color(0xFFD97706)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          prod.shortDescription,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الكود: ${prod.code}  •  القسم: ${cat?.title ?? prod.categoryId}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Actions
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _openProductDialog(context, product: prod),
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        color: const Color(0xFF2563EB),
                        tooltip: 'تعديل المنتج',
                      ),
                      IconButton(
                        onPressed: () => _confirmDeleteProduct(context, prod),
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        color: const Color(0xFFDC2626),
                        tooltip: 'حذف المنتج',
                      ),
                      IconButton(
                        onPressed: () => widget.onNavigate('/product/${prod.id}'),
                        icon: const Icon(Icons.open_in_new_rounded, size: 20),
                        color: const Color(0xFF059669),
                        tooltip: 'عرض المنتج بالمتجر',
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  void _showStatusSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFDC2626) : AppColors.primaryGreen,
      ),
    );
  }

  // Shared Image Picker & Preview Section for both Category & Product dialogs
  Widget _buildImageUploadSection({
    required BuildContext dialogContext,
    required String currentUrl,
    required TextEditingController urlCtrl,
    required bool isUploading,
    required ValueChanged<bool> setUploading,
    required ValueChanged<String> onImagePicked,
    required VoidCallback onManualChanged,
    String title = 'الصورة الرئيسية',
    int maxBase64Chars = 220000,
  }) {
    final bool isLocalDataUri = currentUrl.startsWith('data:image');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 76,
                  height: 76,
                  color: Colors.white,
                  child: ProductImageView(
                    imageUrl: currentUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton.icon(
                      onPressed: isUploading
                          ? null
                          : () async {
                              setUploading(true);
                              try {
                                final encoded = await ImageUploadHelper
                                    .pickAndEncodeImage(
                                  maxBase64Chars: maxBase64Chars,
                                );
                                if (!dialogContext.mounted) return;
                                if (encoded != null) {
                                  onImagePicked(encoded);
                                  _showStatusSnack(
                                    'تم إرفاق الصورة وتجهيزها بنجاح',
                                  );
                                }
                              } catch (e) {
                                _showStatusSnack(
                                  e.toString(),
                                  isError: true,
                                );
                              } finally {
                                if (dialogContext.mounted) {
                                  setUploading(false);
                                }
                              }
                            },
                      icon: isUploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.add_photo_alternate_rounded,
                              size: 18),
                      label: Text(
                        isUploading
                            ? 'جاري تجهيز الصورة...'
                            : 'إرفاق صورة من الجوال / الاستوديو',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (isLocalDataUri)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreenSurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'تم إرفاق صورة من الجهاز بنجاح',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryGreenDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () =>
                                  onImagePicked('assets/images/ac_side.png'),
                              child: const Padding(
                                padding: EdgeInsets.all(2),
                                child: Text(
                                  'تغيير بالرابط',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFDC2626),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      TextField(
                        controller: urlCtrl,
                        onChanged: (_) => onManualChanged(),
                        decoration: const InputDecoration(
                          isDense: true,
                          labelText: 'أو أدخل رابط / مسار الصورة',
                          border: OutlineInputBorder(),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Category Dialog (Add / Edit) ---
  void _openCategoryDialog(BuildContext context, {CategoryModel? category}) {
    final isEdit = category != null;
    final titleCtrl = TextEditingController(text: category?.title ?? '');
    final showcaseCtrl =
        TextEditingController(text: category?.showcaseTitle ?? '');
    final descCtrl = TextEditingController(text: category?.description ?? '');
    final badgeCtrl = TextEditingController(text: category?.badge ?? '');

    String mainImage = category?.imageUrl ?? 'assets/images/ac_side.png';
    final imageCtrl = TextEditingController(
      text: mainImage.startsWith('data:image') ? '' : mainImage,
    );
    final List<String> galleryList = List<String>.from(
      category?.trioImages ?? const [],
    );
    bool isUploadingMain = false;
    bool isUploadingExtra = false;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'تعديل القسم الرئيسي' : 'إضافة قسم رئيسي جديد'),
          content: SizedBox(
            width: 540,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم القسم (مثال: المكيفات الصحراوية)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: showcaseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'العنوان الترويجي للبطاقة الزجاجية (سطران مع \\n)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'وصف القسم',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildImageUploadSection(
                    dialogContext: ctx,
                    title: 'الصورة الرئيسية للقسم',
                    currentUrl: mainImage,
                    urlCtrl: imageCtrl,
                    isUploading: isUploadingMain,
                    maxBase64Chars: 190000,
                    setUploading: (v) =>
                        setDialogState(() => isUploadingMain = v),
                    onImagePicked: (newUrl) {
                      setDialogState(() {
                        mainImage = newUrl;
                        imageCtrl.text =
                            newUrl.startsWith('data:image') ? '' : newUrl;
                      });
                    },
                    onManualChanged: () {
                      setDialogState(() => mainImage = imageCtrl.text.trim());
                    },
                  ),
                  const SizedBox(height: 12),
                  // Optional Extra Showcase Photos (up to 3)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'صور العرض الإضافية على البطاقة (اختياري حتى 3)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            if (galleryList.length < 3)
                              TextButton.icon(
                                onPressed: isUploadingExtra
                                    ? null
                                    : () async {
                                        setDialogState(
                                            () => isUploadingExtra = true);
                                        try {
                                          final picked = await ImageUploadHelper
                                              .pickAndEncodeImage(
                                            maxBase64Chars: 170000,
                                          );
                                          if (!ctx.mounted) return;
                                          if (picked != null) {
                                            setDialogState(() {
                                              galleryList.add(picked);
                                            });
                                            _showStatusSnack(
                                              'تمت إضافة الصورة الإضافية بنجاح',
                                            );
                                          }
                                        } catch (e) {
                                          _showStatusSnack(
                                            e.toString(),
                                            isError: true,
                                          );
                                        } finally {
                                          if (ctx.mounted) {
                                            setDialogState(
                                                () => isUploadingExtra = false);
                                          }
                                        }
                                      },
                                icon: isUploadingExtra
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.add_circle_outline_rounded,
                                        size: 16),
                                label: Text(
                                  isUploadingExtra
                                      ? 'جاري الرفع...'
                                      : 'إضافة صورة',
                                ),
                              ),
                          ],
                        ),
                        if (galleryList.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: List.generate(galleryList.length, (i) {
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 64,
                                      height: 64,
                                      color: Colors.white,
                                      child: ProductImageView(
                                        imageUrl: galleryList[i],
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    left: 2,
                                    child: InkWell(
                                      onTap: () => setDialogState(
                                          () => galleryList.removeAt(i)),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFDC2626),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: badgeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'شارة القسم (اختياري مثل: الأكثر طلباً)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (titleCtrl.text.trim().isEmpty) {
                        _showStatusSnack(
                          'يرجى إدخال اسم القسم أولاً',
                          isError: true,
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      final effectiveMain = mainImage.trim().isNotEmpty
                          ? mainImage.trim()
                          : (galleryList.isNotEmpty
                              ? galleryList.first
                              : 'assets/images/ac_side.png');
                      final effectiveTrio = galleryList.isNotEmpty
                          ? List<String>.from(galleryList)
                          : [effectiveMain];

                      final updated = CategoryModel(
                        id: category?.id ??
                            'cat_${DateTime.now().millisecondsSinceEpoch}',
                        title: titleCtrl.text.trim(),
                        showcaseTitle: showcaseCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        imageUrl: effectiveMain,
                        trioImages: effectiveTrio,
                        iconCode: category?.iconCode ?? 'inventory_2',
                        productCount: category?.productCount ?? 0,
                        badge: badgeCtrl.text.trim(),
                      );

                      final String? syncError = isEdit
                          ? await _catalog.updateCategory(updated)
                          : await _catalog.addCategory(updated);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                      }
                      if (syncError != null) {
                        _showStatusSnack(syncError, isError: true);
                      } else {
                        _showStatusSnack(
                          isEdit
                              ? 'تم حفظ تعديلات القسم ومزامنتها'
                              : 'تمت إضافة القسم ومزامنته بنجاح',
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isSaving
                    ? 'جاري الحفظ...'
                    : (isEdit ? 'حفظ التعديلات' : 'إضافة القسم'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Product Dialog (Add / Edit) ---
  void _openProductDialog(BuildContext context, {ProductModel? product}) {
    final isEdit = product != null;
    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final codeCtrl = TextEditingController(text: product?.code ?? '');
    final shortDescCtrl =
        TextEditingController(text: product?.shortDescription ?? '');
    final detailedDescCtrl =
        TextEditingController(text: product?.detailedDescription ?? '');
    final badgeCtrl = TextEditingController(text: product?.badge ?? '');

    String mainImage = product?.imageUrl ?? 'assets/images/ac_side.png';
    final imageCtrl = TextEditingController(
      text: mainImage.startsWith('data:image') ? '' : mainImage,
    );
    final List<String> extraGallery = List<String>.from(
      (product?.galleryImages ?? const []).where(
        (g) => g.trim().isNotEmpty && g.trim() != mainImage.trim(),
      ),
    );
    final extraUrlCtrl = TextEditingController();
    bool isUploading = false;
    bool isUploadingExtra = false;
    bool isSaving = false;

    String selectedCategory = product?.categoryId ??
        (_catalog.categories.isNotEmpty
            ? _catalog.categories.first.id
            : 'air_conditioners');
    bool isFeatured = product?.isFeatured ?? false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(isEdit ? 'تعديل المنتج' : 'إضافة منتج أساسي أو فرعي جديد'),
          content: SizedBox(
            width: 580,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Category Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'القسم الرئيسي التابع له المنتج',
                      border: OutlineInputBorder(),
                    ),
                    items: _catalog.categories
                        .map((c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.title),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المنتج بالكامل',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: codeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'كود المنتج (مثال: ASD-AC-500)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: badgeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'شارة (مثال: الأكثر مبيعاً)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: shortDescCtrl,
                    decoration: const InputDecoration(
                      labelText: 'وصف تسويقي مختصر',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: detailedDescCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'الوصف التفصيلي للمنتج',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildImageUploadSection(
                    dialogContext: ctx,
                    title: 'الصورة الرئيسية للمنتج (تظهر أولاً في البطاقة)',
                    currentUrl: mainImage,
                    urlCtrl: imageCtrl,
                    isUploading: isUploading,
                    maxBase64Chars: 170000,
                    setUploading: (v) => setDialogState(() => isUploading = v),
                    onImagePicked: (newUrl) {
                      setDialogState(() {
                        mainImage = newUrl;
                        imageCtrl.text =
                            newUrl.startsWith('data:image') ? '' : newUrl;
                      });
                    },
                    onManualChanged: () {
                      setDialogState(() => mainImage = imageCtrl.text.trim());
                    },
                  ),
                  const SizedBox(height: 12),

                  // Introductory / Catalog Gallery Photos (shown vertically like Thulth Clay)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'الصور التعريفية الإضافية للمنتج',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'تظهر متتابعة أسفل الصورة الرئيسية مثل قسم مكيف ثلث جدار طين (${extraGallery.length} صور)',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: isUploadingExtra
                                  ? null
                                  : () async {
                                      setDialogState(
                                          () => isUploadingExtra = true);
                                      try {
                                        final picked = await ImageUploadHelper
                                            .pickAndEncodeImage(
                                          maxBase64Chars: 135000,
                                        );
                                        if (!ctx.mounted) return;
                                        if (picked != null) {
                                          setDialogState(() {
                                            extraGallery.add(picked);
                                          });
                                          _showStatusSnack(
                                            'تمت إضافة الصورة التعريفية بنجاح',
                                          );
                                        }
                                      } catch (e) {
                                        _showStatusSnack(
                                          e.toString(),
                                          isError: true,
                                        );
                                      } finally {
                                        if (ctx.mounted) {
                                          setDialogState(
                                              () => isUploadingExtra = false);
                                        }
                                      }
                                    },
                              icon: isUploadingExtra
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 16,
                                    ),
                              label: Text(
                                isUploadingExtra
                                    ? 'جاري الرفع...'
                                    : 'إضافة صورة تعريفية',
                                style: const TextStyle(fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: extraUrlCtrl,
                                decoration: const InputDecoration(
                                  isDense: true,
                                  labelText: 'أو أضف رابط / مسار صورة تعريفية',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () {
                                final url = extraUrlCtrl.text.trim();
                                if (url.isEmpty) return;
                                setDialogState(() {
                                  extraGallery.add(url);
                                  extraUrlCtrl.clear();
                                });
                              },
                              child: const Text('إدراج'),
                            ),
                          ],
                        ),
                        if (extraGallery.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: List.generate(extraGallery.length, (i) {
                              return Container(
                                width: 88,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: AppColors.borderLight),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(9),
                                          ),
                                          child: SizedBox(
                                            width: 88,
                                            height: 74,
                                            child: ProductImageView(
                                              imageUrl: extraGallery[i],
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 3,
                                          right: 3,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 5,
                                              vertical: 1,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.black.withAlpha(160),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${i + 1}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 3,
                                          left: 3,
                                          child: InkWell(
                                            onTap: () => setDialogState(() =>
                                                extraGallery.removeAt(i)),
                                            child: Container(
                                              padding: const EdgeInsets.all(2),
                                              decoration: const BoxDecoration(
                                                color: Color(0xFFDC2626),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.close_rounded,
                                                size: 13,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        InkWell(
                                          onTap: i > 0
                                              ? () => setDialogState(() {
                                                    final item = extraGallery
                                                        .removeAt(i);
                                                    extraGallery.insert(
                                                        i - 1, item);
                                                  })
                                              : null,
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 12,
                                              color: i > 0
                                                  ? AppColors.primaryGreen
                                                  : Colors.grey.shade300,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: i < extraGallery.length - 1
                                              ? () => setDialogState(() {
                                                    final item = extraGallery
                                                        .removeAt(i);
                                                    extraGallery.insert(
                                                        i + 1, item);
                                                  })
                                              : null,
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.arrow_back_ios_new_rounded,
                                              size: 12,
                                              color: i < extraGallery.length - 1
                                                  ? AppColors.primaryGreen
                                                  : Colors.grey.shade300,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  SwitchListTile(
                    title: const Text('تمييز المنتج (عرضه في الواجهة المميزة)'),
                    value: isFeatured,
                    activeTrackColor: AppColors.primaryGreen,
                    onChanged: (val) => setDialogState(() => isFeatured = val),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (nameCtrl.text.trim().isEmpty) {
                        _showStatusSnack(
                          'يرجى إدخال اسم المنتج أولاً',
                          isError: true,
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      final effectiveImage = mainImage.trim().isNotEmpty
                          ? mainImage.trim()
                          : 'assets/images/ac_side.png';
                      final preservedGallery = <String>[
                        effectiveImage,
                        ...extraGallery
                            .map((g) => g.trim())
                            .where((g) => g.isNotEmpty && g != effectiveImage),
                      ];

                      final updated = ProductModel(
                        id: product?.id ??
                            'prod_${DateTime.now().millisecondsSinceEpoch}',
                        categoryId: selectedCategory,
                        name: nameCtrl.text.trim(),
                        code: codeCtrl.text.trim(),
                        shortDescription: shortDescCtrl.text.trim(),
                        detailedDescription: detailedDescCtrl.text.trim(),
                        imageUrl: effectiveImage,
                        galleryImages: preservedGallery,
                        specifications: product?.specifications ?? {
                          'الضمان': 'سنتان شامل',
                          'بلد الصنع': 'صناعة يمنية — الصديق الصيفي',
                        },
                        isFeatured: isFeatured,
                        badge: badgeCtrl.text.trim(),
                      );

                      final String? syncError = isEdit
                          ? await _catalog.updateProduct(updated)
                          : await _catalog.addProduct(updated);
                      if (ctx.mounted) {
                        Navigator.pop(ctx);
                      }
                      if (syncError != null) {
                        _showStatusSnack(syncError, isError: true);
                      } else {
                        _showStatusSnack(
                          isEdit
                              ? 'تم حفظ تعديلات المنتج ومزامنتها'
                              : 'تمت إضافة المنتج ومزامنته بنجاح',
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isSaving
                    ? 'جاري الحفظ...'
                    : (isEdit ? 'حفظ التعديلات' : 'إضافة المنتج'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Confirm Deletions ---
  void _confirmDeleteCategory(BuildContext context, CategoryModel cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف القسم'),
        content: Text('هل أنت متأكد من حذف قسم "${cat.title}" وجميع المنتجات المرتبطة به؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final err = await _catalog.deleteCategory(cat.id);
              if (err != null) _showStatusSnack(err, isError: true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('نعم، احذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteProduct(BuildContext context, ProductModel prod) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف المنتج'),
        content: Text('هل أنت متأكد من حذف منتج "${prod.name}"؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final err = await _catalog.deleteProduct(prod.id);
              if (err != null) _showStatusSnack(err, isError: true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('نعم، احذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmResetDefaults(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة البيانات الافتراضية'),
        content: const Text('سيتم استعادة جميع الأقسام والمنتجات الأصلية للمصنع. هل تود المتابعة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final err = await _catalog.resetToDefaults();
              if (err != null) _showStatusSnack(err, isError: true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            child: const Text('استعادة الافتراضي', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
