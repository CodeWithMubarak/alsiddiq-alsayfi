import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/subcategory_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/image_upload_helper.dart';
import '../../widgets/product_image_view.dart';

class AdminCategoriesManager extends StatefulWidget {
  final void Function(CategoryModel? category) onOpenCategoryDialog;
  final void Function(String message, {bool isError}) onStatus;

  const AdminCategoriesManager({
    super.key,
    required this.onOpenCategoryDialog,
    required this.onStatus,
  });

  @override
  State<AdminCategoriesManager> createState() => _AdminCategoriesManagerState();
}

class _AdminCategoriesManagerState extends State<AdminCategoriesManager> {
  final CatalogService _catalog = CatalogService.instance;

  Future<void> _confirmDeleteCategory(CategoryModel cat) async {
    final isCore = CatalogService.isCoreCategory(cat.id);
    final prodCount = _catalog.getProductsByCategory(cat.id).length;
    final subCount = _catalog.getSubcategoriesByCategory(cat.id).length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف القسم الرئيسي'),
        content: Text(
          isCore
              ? 'تحذير: القسم «${cat.title}» من الأقسام الستة الأساسية في الموقع!\n'
                  'سيتم حذف القسم مع $subCount قسماً فرعياً و$prodCount منتجاً مرتبطاً به.\n'
                  'هل أنت متأكد تماماً من الحذف؟ (يمكنك إخفاؤه بدلاً من حذفه)'
              : 'سيتم حذف القسم «${cat.title}» مع $subCount قسماً فرعياً و$prodCount منتجاً. هل تؤكد الحذف؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('تأكيد الحذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final err = await _catalog.deleteCategory(cat.id);
    widget.onStatus(
      err ?? 'تم حذف القسم الرئيسي بنجاح',
      isError: err != null,
    );
  }

  Future<void> _confirmDeleteSubcategory(SubcategoryModel sub) async {
    final linkedCount = _catalog.getProductsBySubcategory(sub.id).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد حذف القسم الفرعي'),
        content: Text(
          'هل تريد حذف القسم الفرعي «${sub.title}»؟\n'
          'سيتم الإبقاء على المنتجات المرتبطة ($linkedCount) داخل القسم الرئيسي ولن تُحذف.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف القسم الفرعي'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final err = await _catalog.deleteSubcategory(sub.id);
    widget.onStatus(
      err ?? 'تم حذف القسم الفرعي مع الحفاظ على المنتجات',
      isError: err != null,
    );
  }

  void _openMoveSubcategoryDialog(SubcategoryModel sub) {
    final categories = _catalog.categories;
    String targetId = sub.parentCategoryId;
    bool isMoving = false;
    final linkedCount = _catalog.getProductsBySubcategory(sub.id).length;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('نقل القسم الفرعي: ${sub.title}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'سيتم نقل هذا القسم الفرعي مع تحديث القسم الرئيسي لجميع المنتجات المرتبطة به ($linkedCount منتج) تلقائياً.',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: targetId,
                  decoration: const InputDecoration(
                    labelText: 'القسم الرئيسي الهدف',
                    border: OutlineInputBorder(),
                  ),
                  items: categories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.title),
                        ),
                      )
                      .toList(),
                  onChanged: isMoving
                      ? null
                      : (v) {
                          if (v != null) setDialogState(() => targetId = v);
                        },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isMoving ? null : () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: isMoving || targetId == sub.parentCategoryId
                  ? null
                  : () async {
                      setDialogState(() => isMoving = true);
                      final err = await _catalog.moveSubcategoryToParent(
                        sub.id,
                        targetId,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      widget.onStatus(
                        err ?? 'تم نقل القسم الفرعي والمنتجات المرتبطة بنجاح',
                        isError: err != null,
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(isMoving ? 'جاري النقل...' : 'تأكيد النقل'),
            ),
          ],
        ),
      ),
    );
  }

  void _openSubcategoryDialog({SubcategoryModel? existing, String? presetParent}) {
    final categories = _catalog.categories;
    if (categories.isEmpty) {
      widget.onStatus('أضف قسماً رئيسياً أولاً', isError: true);
      return;
    }

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final badgeCtrl = TextEditingController(text: existing?.badge ?? '');
    final altCtrl = TextEditingController(text: existing?.altText ?? '');
    final imgCtrl = TextEditingController(
      text: (existing?.imageUrl ?? '').startsWith('data:image')
          ? ''
          : (existing?.imageUrl ?? ''),
    );
    String parentId = existing?.parentCategoryId ??
        presetParent ??
        categories.first.id;
    String imageUrl = existing?.imageUrl ?? '';
    bool isVisible = existing?.isVisible ?? true;
    bool isUploading = false;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing != null ? 'تعديل القسم الفرعي' : 'إضافة قسم فرعي جديد',
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: parentId,
                    decoration: const InputDecoration(
                      labelText: 'القسم الرئيسي الأب',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.title),
                          ),
                        )
                        .toList(),
                    onChanged: existing != null
                        ? null
                        : (v) {
                            if (v != null) setDialogState(() => parentId = v);
                          },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم القسم الفرعي',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'وصف القسم الفرعي',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: badgeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'شارة القسم الفرعي (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 64,
                          height: 64,
                          color: const Color(0xFFF1F5F9),
                          child: imageUrl.isEmpty
                              ? const Icon(Icons.image_outlined)
                              : ProductImageView(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.contain,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isUploading
                              ? null
                              : () async {
                                  setDialogState(() => isUploading = true);
                                  try {
                                    final picked = await ImageUploadHelper
                                        .pickAndEncodeImage(
                                      maxBase64Chars: 750000,
                                    );
                                    if (!ctx.mounted) return;
                                    if (picked != null) {
                                      setDialogState(() {
                                        imageUrl = picked;
                                        imgCtrl.clear();
                                      });
                                    }
                                  } catch (e) {
                                    widget.onStatus(e.toString(), isError: true);
                                  } finally {
                                    if (ctx.mounted) {
                                      setDialogState(() => isUploading = false);
                                    }
                                  }
                                },
                          icon: const Icon(Icons.upload_rounded, size: 16),
                          label: Text(
                            isUploading
                                ? 'جاري التحميل...'
                                : 'إرفاق صورة للقسم الفرعي',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: imgCtrl,
                    onChanged: (v) =>
                        setDialogState(() => imageUrl = v.trim()),
                    decoration: const InputDecoration(
                      labelText: 'أو رابط/مسار الصورة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: altCtrl,
                    decoration: const InputDecoration(
                      labelText: 'النص البديل للصورة (Alt Text)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isVisible,
                    title: const Text('إظهار القسم الفرعي للزوار'),
                    onChanged: (v) => setDialogState(() => isVisible = v),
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
                        widget.onStatus('يرجى إدخال اسم القسم الفرعي',
                            isError: true);
                        return;
                      }
                      setDialogState(() => isSaving = true);
                      final model = SubcategoryModel(
                        id: existing?.id ?? '',
                        parentCategoryId: parentId,
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        imageUrl: imageUrl.trim(),
                        altText: altCtrl.text.trim(),
                        badge: badgeCtrl.text.trim(),
                        sortOrder: existing?.sortOrder ?? 0,
                        isVisible: isVisible,
                      );
                      final err = existing != null
                          ? await _catalog.updateSubcategory(model)
                          : await _catalog.addSubcategory(model);
                      if (ctx.mounted) Navigator.pop(ctx);
                      widget.onStatus(
                        err ??
                            (existing != null
                                ? 'تم حفظ تعديلات القسم الفرعي'
                                : 'تمت إضافة القسم الفرعي بنجاح'),
                        isError: err != null,
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(
                isSaving
                    ? 'جاري الحفظ...'
                    : (existing != null ? 'حفظ التعديلات' : 'إضافة القسم الفرعي'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = _catalog.categories;
    final subcategories = _catalog.subcategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main categories header
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Text(
              'إدارة الأقسام الرئيسية (${categories.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openSubcategoryDialog(),
                  icon: const Icon(Icons.account_tree_outlined, size: 17),
                  label: const Text('إضافة قسم فرعي جديد'),
                ),
                ElevatedButton.icon(
                  onPressed: () => widget.onOpenCategoryDialog(null),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة قسم رئيسي جديد'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final cat = categories[index];
            final prodCount = _catalog.getProductsByCategory(cat.id).length;
            final childSubs = _catalog.getSubcategoriesByCategory(cat.id);

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: cat.isVisible
                      ? AppColors.borderLight
                      : const Color(0xFFF59E0B),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 64,
                          height: 64,
                          color: const Color(0xFFF1F5F9),
                          child: ProductImageView(
                            imageUrl: cat.imageUrl,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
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
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGreenSurface,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$prodCount منتج • ${childSubs.length} فرعي',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                ),
                                if (!cat.isVisible)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'مخفي عن الزوار',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cat.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'تحريك لأعلى',
                        onPressed: index == 0
                            ? null
                            : () => _catalog.moveCategoryOrder(cat.id, -1),
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                      IconButton(
                        tooltip: 'تحريك لأسفل',
                        onPressed: index == categories.length - 1
                            ? null
                            : () => _catalog.moveCategoryOrder(cat.id, 1),
                        icon: const Icon(Icons.arrow_downward_rounded),
                      ),
                      IconButton(
                        tooltip: cat.isVisible ? 'إخفاء القسم' : 'إظهار القسم',
                        onPressed: () async {
                          final err =
                              await _catalog.toggleCategoryVisibility(cat.id);
                          widget.onStatus(
                            err ??
                                (cat.isVisible
                                    ? 'تم إخفاء القسم عن الزوار'
                                    : 'تم إظهار القسم للزوار'),
                            isError: err != null,
                          );
                        },
                        icon: Icon(
                          cat.isVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                      IconButton(
                        tooltip: 'تعديل القسم',
                        onPressed: () => widget.onOpenCategoryDialog(cat),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                      IconButton(
                        tooltip: 'حذف القسم',
                        onPressed: () => _confirmDeleteCategory(cat),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                  if (childSubs.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: childSubs.map((s) {
                        return Chip(
                          label: Text(
                            s.isVisible ? s.title : '${s.title} (مخفي)',
                          ),
                          avatar: const Icon(
                            Icons.subdirectory_arrow_left_rounded,
                            size: 16,
                          ),
                          onDeleted: () => _openSubcategoryDialog(existing: s),
                          deleteIcon: const Icon(Icons.edit_outlined, size: 16),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 28),
        Text(
          'إدارة الأقسام الفرعية (${subcategories.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        if (subcategories.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Center(
              child: Text(
                'لا توجد أقسام فرعية مضافة حالياً. اضغط «إضافة قسم فرعي جديد» للبدء.',
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: subcategories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final sub = subcategories[idx];
              final parent = _catalog.getCategoryById(sub.parentCategoryId);
              final prodCount =
                  _catalog.getProductsBySubcategory(sub.id).length;

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    if (sub.imageUrl.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: ProductImageView(
                              imageUrl: sub.imageUrl,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sub.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'القسم الأب: ${parent?.title ?? sub.parentCategoryId} • $prodCount منتج مرتبط',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                          if (sub.description.isNotEmpty)
                            Text(
                              sub.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          tooltip: 'ترتيب لأعلى',
                          onPressed: () =>
                              _catalog.moveSubcategoryOrder(sub.id, -1),
                          icon: const Icon(Icons.arrow_upward_rounded, size: 19),
                        ),
                        IconButton(
                          tooltip: 'ترتيب لأسفل',
                          onPressed: () =>
                              _catalog.moveSubcategoryOrder(sub.id, 1),
                          icon:
                              const Icon(Icons.arrow_downward_rounded, size: 19),
                        ),
                        IconButton(
                          tooltip: sub.isVisible ? 'إخفاء' : 'إظهار',
                          onPressed: () =>
                              _catalog.toggleSubcategoryVisibility(sub.id),
                          icon: Icon(
                            sub.isVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 19,
                          ),
                        ),
                        IconButton(
                          tooltip: 'نقل إلى قسم رئيسي آخر',
                          onPressed: () => _openMoveSubcategoryDialog(sub),
                          icon: const Icon(
                            Icons.drive_file_move_outlined,
                            size: 19,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        IconButton(
                          tooltip: 'تعديل القسم الفرعي',
                          onPressed: () =>
                              _openSubcategoryDialog(existing: sub),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 19,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        IconButton(
                          tooltip: 'حذف القسم الفرعي',
                          onPressed: () => _confirmDeleteSubcategory(sub),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: Color(0xFFDC2626),
                          ),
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
}
