import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/site_content_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/image_upload_helper.dart';
import '../../../data/services/site_content_service.dart';
import '../../widgets/product_image_view.dart';

class AdminSiteContentTab extends StatefulWidget {
  final bool isDesktop;
  final void Function(String message, {bool isError}) onStatus;

  const AdminSiteContentTab({
    super.key,
    required this.isDesktop,
    required this.onStatus,
  });

  @override
  State<AdminSiteContentTab> createState() => _AdminSiteContentTabState();
}

class _AdminSiteContentTabState extends State<AdminSiteContentTab> {
  final SiteContentService _content = SiteContentService.instance;
  final Map<String, TextEditingController> _controllers = {};
  String _selectedPageId = SiteContentService.pages.first.id;
  String _searchQuery = '';
  bool _showPreview = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _syncControllersFromService();
    _content.addListener(_onServiceUpdated);
  }

  @override
  void dispose() {
    _content.removeListener(_onServiceUpdated);
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onServiceUpdated() {
    if (!mounted || _isSaving) return;
    _syncControllersFromService(onlyUntouched: true);
    setState(() {});
  }

  void _syncControllersFromService({bool onlyUntouched = false}) {
    for (final def in SiteContentService.textFields) {
      final liveVal = _content.text(def.key, def.defaultValue);
      final existing = _controllers[def.key];
      if (existing == null) {
        _controllers[def.key] = TextEditingController(text: liveVal);
      } else if (!onlyUntouched) {
        existing.text = liveVal;
      }
    }
  }

  Map<String, String> _dirtyUpdatesForPage(String pageId) {
    final Map<String, String> updates = {};
    for (final def in _content.fieldsForPage(pageId)) {
      final current = _content.text(def.key, def.defaultValue);
      final draft = _controllers[def.key]?.text ?? current;
      if (draft != current) {
        updates[def.key] = draft;
      }
    }
    return updates;
  }

  void _discardPageDrafts(String pageId) {
    for (final def in _content.fieldsForPage(pageId)) {
      _controllers[def.key]?.text = _content.text(def.key, def.defaultValue);
    }
    setState(() {});
    widget.onStatus('تم التراجع عن التعديلات غير المحفوظة لهذه الصفحة');
  }

  Future<void> _savePageChanges(String pageId) async {
    final updates = _dirtyUpdatesForPage(pageId);
    if (updates.isEmpty) {
      widget.onStatus('لا توجد تغييرات جديدة للحفظ في هذه الصفحة');
      return;
    }

    setState(() => _isSaving = true);
    final err = await _content.updatePageTexts(updates);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (err != null) {
      widget.onStatus(err, isError: true);
    } else {
      widget.onStatus(
        'تم حفظ ${updates.length} تعديلاً ومزامنتها فوراً مع موقع الزوار',
      );
    }
  }

  Future<void> _restorePreviousForField(SiteTextFieldDef def) async {
    for (final rev in _content.revisions) {
      if (rev.targetType == 'site_text' && rev.targetKey == def.key) {
        _controllers[def.key]?.text = rev.beforeValue;
        setState(() {});
        widget.onStatus('تمت تعبئة النص السابق في المحرر؛ اضغط حفظ لتثبيته');
        return;
      }
    }
    _controllers[def.key]?.text = def.defaultValue;
    setState(() {});
    widget.onStatus('تمت استعادة النص الافتراضي في المحرر');
  }

  Iterable<String> _allCatalogMediaUrls() {
    final catalog = CatalogService.instance;
    return <String>[
      for (final c in catalog.categories) ...[c.imageUrl, ...c.trioImages],
      for (final s in catalog.subcategories) s.imageUrl,
      for (final p in catalog.products) ...[p.imageUrl, ...p.galleryImages],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final selectedPage = SiteContentService.pages.firstWhere(
      (p) => p.id == _selectedPageId,
      orElse: () => SiteContentService.pages.first,
    );
    final query = _searchQuery.trim().toLowerCase();
    final pageFields = _content.fieldsForPage(selectedPage.id).where((f) {
      if (query.isEmpty) return true;
      return f.label.toLowerCase().contains(query) ||
          f.key.toLowerCase().contains(query) ||
          (_controllers[f.key]?.text.toLowerCase().contains(query) ?? false);
    }).toList();
    final pageMedia = _content.mediaForPage(selectedPage.id);
    final dirtyMap = _dirtyUpdatesForPage(selectedPage.id);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top action bar
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'محرر محتوى الموقع المباشر',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          selectedPage.description,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          selected: _showPreview,
                          label: const Text('معاينة قبل الحفظ'),
                          avatar: const Icon(Icons.visibility_outlined, size: 16),
                          onSelected: (v) => setState(() => _showPreview = v),
                        ),
                        if (dirtyMap.isNotEmpty)
                          OutlinedButton.icon(
                            onPressed: _isSaving
                                ? null
                                : () => _discardPageDrafts(selectedPage.id),
                            icon: const Icon(Icons.close_rounded, size: 16),
                            label: const Text('إلغاء'),
                          ),
                        ElevatedButton.icon(
                          onPressed: _isSaving
                              ? null
                              : () => _savePageChanges(selectedPage.id),
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_rounded, size: 17),
                          label: Text(
                            dirtyMap.isEmpty
                                ? 'حفظ التغييرات'
                                : 'حفظ التغييرات (${dirtyMap.length})',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Page selector chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SiteContentService.pages.map((page) {
                    final active = page.id == _selectedPageId;
                    return ChoiceChip(
                      selected: active,
                      label: Text(page.title),
                      selectedColor: AppColors.primaryGreenSurface,
                      labelStyle: TextStyle(
                        fontWeight:
                            active ? FontWeight.bold : FontWeight.w500,
                        color: active
                            ? AppColors.primaryGreenDark
                            : const Color(0xFF334155),
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedPageId = page.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن أي عبارة أو حقل داخل الصفحة المختارة...',
                    prefixIcon: Icon(Icons.search_rounded),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),

          // Visual Media Slots for the selected page
          if (pageMedia.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'الصور والمواد المرئية (${selectedPage.title})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            ...pageMedia.map((slot) => _buildMediaSlotCard(slot)),
          ],

          const SizedBox(height: 20),
          Text(
            'النصوص والعناوين (${pageFields.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),

          if (pageFields.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Center(
                child: Text('لا توجد نصوص مطابقة لعبارة البحث الحالية'),
              ),
            )
          else
            ...pageFields.map((def) => _buildTextFieldCard(def)),
        ],
      ),
    );
  }

  Widget _buildTextFieldCard(SiteTextFieldDef def) {
    final currentLive = _content.text(def.key, def.defaultValue);
    final ctrl = _controllers[def.key]!;
    final draft = ctrl.text;
    final isDirty = draft != currentLive;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDirty ? AppColors.primaryGreen : AppColors.borderLight,
          width: isDirty ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                def.label,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Wrap(
                spacing: 6,
                children: [
                  TextButton.icon(
                    onPressed: () => _restorePreviousForField(def),
                    icon: const Icon(Icons.history_rounded, size: 15),
                    label: const Text('استعادة النص السابق'),
                  ),
                  if (isDirty)
                    TextButton(
                      onPressed: () {
                        ctrl.text = currentLive;
                        setState(() {});
                      },
                      child: const Text('إلغاء'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'المحتوى الحالي الظاهر للزوار:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currentLive.isEmpty ? '(فارغ / مخفي)' : currentLive,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: ctrl,
            maxLines: def.multiline ? 3 : 1,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'تعديل النص',
              hintText: def.hint.isNotEmpty ? def.hint : null,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_showPreview && isDirty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryGreenSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.primaryGreen.withAlpha(90),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'معاينة قبل الحفظ:',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    draft.isEmpty ? '(سيظهر فارغاً / مخفياً)' : draft,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMediaSlotCard(SiteMediaSlotDef slot) {
    final current = _content.media(slot.key);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 82,
              height: 82,
              color: const Color(0xFFF1F5F9),
              child: ProductImageView(
                imageUrl: current.url,
                fit: BoxFit.contain,
                placeholder: const Icon(
                  Icons.image_outlined,
                  color: Color(0xFF94A3B8),
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'النص البديل: ${current.alt.isEmpty ? "غير محدد" : current.alt}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  current.url.isEmpty
                      ? 'الحالة: بدون صورة حالياً'
                      : (current.url.startsWith('data:image')
                          ? 'المصدر: صورة مرفوعة من الجهاز'
                          : 'المصدر: ${current.url}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => _openMediaEditorDialog(slot, current),
            icon: const Icon(Icons.photo_camera_back_outlined, size: 16),
            label: const Text('تعديل الصورة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreenSurface,
              foregroundColor: AppColors.primaryGreenDark,
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  void _openMediaEditorDialog(SiteMediaSlotDef slot, SiteMediaValue current) {
    final urlCtrl = TextEditingController(
      text: current.url.startsWith('data:image') ? '' : current.url,
    );
    final altCtrl = TextEditingController(text: current.alt);
    String draftUrl = current.url;
    bool isUploading = false;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final stillUsedElsewhere = current.url.trim().isNotEmpty &&
              current.url.trim() != draftUrl.trim() &&
              _content.isImageUrlStillUsed(
                current.url,
                excludingSlotKey: slot.key,
                externalReferencedUrls: _allCatalogMediaUrls(),
              );

          return AlertDialog(
            title: Text('تعديل: ${slot.label}'),
            content: SizedBox(
              width: 500,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 180,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: draftUrl.trim().isEmpty
                          ? const Center(
                              child: Text('معاينة الصورة (بدون صورة حالياً)'),
                            )
                          : ProductImageView(
                              imageUrl: draftUrl,
                              fit: BoxFit.contain,
                            ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: isUploading
                          ? null
                          : () async {
                              setDialogState(() => isUploading = true);
                              try {
                                final picked =
                                    await ImageUploadHelper.pickAndEncodeImage(
                                  maxBase64Chars: 6000000,
                                );
                                if (!ctx.mounted) return;
                                if (picked != null) {
                                  setDialogState(() {
                                    draftUrl = picked;
                                    urlCtrl.clear();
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
                      icon: isUploading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file_rounded, size: 18),
                      label: Text(
                        isUploading
                            ? 'جاري تجهيز الصورة...'
                            : 'رفع صورة جديدة من الجهاز',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreenSurface,
                        foregroundColor: AppColors.primaryGreenDark,
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: urlCtrl,
                      onChanged: (v) =>
                          setDialogState(() => draftUrl = v.trim()),
                      decoration: const InputDecoration(
                        labelText: 'أو رابط/مسار الصورة',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: altCtrl,
                      decoration: const InputDecoration(
                        labelText: 'النص البديل للصورة (Alt Text)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (stillUsedElsewhere) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'ملاحظة أمان: الصورة السابقة مستخدمة في موضع آخر ولن يتم حذفها.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryGreenDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving
                    ? null
                    : () {
                        setDialogState(() {
                          draftUrl = slot.defaultUrl;
                          urlCtrl.text = slot.defaultUrl;
                          altCtrl.text = slot.defaultAlt;
                        });
                      },
                child: const Text('استعادة الافتراضي'),
              ),
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        setDialogState(() => isSaving = true);
                        final err = await _content.updateMediaSlot(
                          slot.key,
                          url: draftUrl,
                          alt: altCtrl.text,
                          externalReferencedUrls: _allCatalogMediaUrls(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (err != null) {
                          widget.onStatus(err, isError: true);
                        } else {
                          widget.onStatus('تم حفظ الصورة وتحديث الموقع فوراً');
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                ),
                child: Text(isSaving ? 'جاري الحفظ...' : 'حفظ التغييرات'),
              ),
            ],
          );
        },
      ),
    );
  }
}
