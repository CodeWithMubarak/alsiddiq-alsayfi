import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/site_content_model.dart';
import '../../../data/services/catalog_service.dart';
import '../../../data/services/site_content_service.dart';

class AdminRevisionsTab extends StatefulWidget {
  final void Function(String message, {bool isError}) onStatus;

  const AdminRevisionsTab({
    super.key,
    required this.onStatus,
  });

  @override
  State<AdminRevisionsTab> createState() => _AdminRevisionsTabState();
}

class _AdminRevisionsTabState extends State<AdminRevisionsTab> {
  final SiteContentService _content = SiteContentService.instance;
  String? _restoringId;

  Future<void> _confirmAndRestore(ContentRevisionModel rev) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة نسخة سابقة'),
        content: Text(
          'هل تريد استعادة المحتوى السابق لـ «${rev.pageName}»؟\nسيتم تطبيق الاستعادة فوراً على موقع الزوار وتسجيلها في السجل.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('استعادة الآن'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _restoringId = rev.id);
    final err = await _content.restoreRevision(
      rev,
      externalRestoreHandler: CatalogService.instance.restoreEntityRevision,
    );
    if (!mounted) return;
    setState(() => _restoringId = null);

    if (err != null) {
      widget.onStatus(err, isError: true);
    } else {
      widget.onStatus('تمت استعادة النسخة السابقة بنجاح');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _content,
      builder: (context, _) {
        final revisions = _content.revisions;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'سجل تعديلات المحتوى والأقسام (${revisions.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'يتم توثيق القيمة قبل وبعد كل تعديل مع التاريخ واسم المستخدم، مع إمكانية استعادة أي نسخة سابقة.',
                style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),
              if (revisions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: const Center(
                    child: Text('لا توجد تعديلات مسجلة بعد.'),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: revisions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final rev = revisions[index];
                    final isBusy = _restoringId == rev.id;
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              Text(
                                rev.pageName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: isBusy || rev.beforeValue.isEmpty
                                    ? null
                                    : () => _confirmAndRestore(rev),
                                icon: isBusy
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.restore_rounded,
                                        size: 16),
                                label: const Text('استعادة هذه النسخة'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.primaryGreenSurface,
                                  foregroundColor: AppColors.primaryGreenDark,
                                  elevation: 0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'المنفّذ: ${rev.editedBy}  •  التاريخ: ${rev.editedAt}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildDiffLine(
                            label: 'قبل التعديل',
                            value: rev.beforeValue.isEmpty
                                ? '(جديد / فارغ)'
                                : rev.beforeValue,
                            bgColor: const Color(0xFFFEF2F2),
                            textColor: const Color(0xFF991B1B),
                          ),
                          const SizedBox(height: 6),
                          _buildDiffLine(
                            label: 'بعد التعديل',
                            value: rev.afterValue,
                            bgColor: const Color(0xFFECFDF5),
                            textColor: const Color(0xFF065F46),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiffLine({
    required String label,
    required String value,
    required Color bgColor,
    required Color textColor,
  }) {
    final truncated =
        value.length > 260 ? '${value.substring(0, 260)}...' : value;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $truncated',
        style: TextStyle(
          fontSize: 12,
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
