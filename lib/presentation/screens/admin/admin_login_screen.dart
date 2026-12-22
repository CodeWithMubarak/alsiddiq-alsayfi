import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/services/admin_auth_service.dart';

class AdminLoginScreen extends StatefulWidget {
  final VoidCallback onOpenStorefront;

  const AdminLoginScreen({
    super.key,
    required this.onOpenStorefront,
  });

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _resetEmailCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _showResetPassword = false;
  PasswordResetResult? _resetResult;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _resetEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (AdminAuthService.instance.isBusy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await AdminAuthService.instance.signIn(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
  }

  void _openResetView() {
    setState(() {
      _showResetPassword = true;
      _resetResult = null;
      if (_resetEmailCtrl.text.trim().isEmpty &&
          _emailCtrl.text.trim().isNotEmpty) {
        _resetEmailCtrl.text = _emailCtrl.text.trim();
      }
    });
  }

  void _backToLoginView() {
    setState(() {
      _showResetPassword = false;
      _resetResult = null;
    });
  }

  Future<void> _submitReset() async {
    if (AdminAuthService.instance.isResetBusy) return;
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;
    final result = await AdminAuthService.instance.sendPasswordResetEmail(
      email: _resetEmailCtrl.text,
    );
    if (mounted) {
      setState(() => _resetResult = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AdminAuthService.instance,
      builder: (context, _) {
        final auth = AdminAuthService.instance;
        final isUnauthorized = auth.status == AdminAuthStatus.unauthorized;
        final isLoading = auth.status == AdminAuthStatus.loading;

        return Scaffold(
          backgroundColor: const Color(0xFFF1F5F9),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.borderLight),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(14),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: isLoading
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: AppColors.primaryGreen,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'جاري التحقق من صلاحية المدير...',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                        )
                      : isUnauthorized
                          ? _buildUnauthorizedView(auth)
                          : _showResetPassword
                              ? _buildResetPasswordForm(auth)
                              : _buildLoginForm(auth),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnauthorizedView(AdminAuthService auth) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CircleAvatar(
          radius: 34,
          backgroundColor: Color(0xFFFEE2E2),
          child: Icon(
            Icons.gpp_bad_rounded,
            size: 36,
            color: Color(0xFFDC2626),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'حساب غير مصرح له',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          auth.errorMessage ??
              'ليس لهذا الحساب صلاحية مدير معتمدة في قاعدة البيانات.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF475569),
            height: 1.6,
          ),
        ),
        const SizedBox(height: 22),
        ElevatedButton.icon(
          onPressed: auth.signOut,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('تسجيل الخروج واستخدام حساب مدير'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: widget.onOpenStorefront,
          icon: const Icon(Icons.storefront_rounded, size: 18),
          label: const Text('العودة إلى الموقع الرسمي'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(AdminAuthService auth) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withAlpha(24),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                size: 38,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'تسجيل دخول المدير',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'لوحة تحكم مصنع الصديق الصيفي — وصول محمي بصلاحيات موثوقة',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 22),

          if (auth.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      auth.errorMessage!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF991B1B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'البريد الإلكتروني للمدير',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty || !text.contains('@')) {
                return 'يرجى إدخال بريد إلكتروني صحيح';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'إظهار' : 'إخفاء',
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) {
              if ((value ?? '').isEmpty) {
                return 'يرجى إدخال كلمة المرور';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),

          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: auth.isBusy ? null : _openResetView,
              child: const Text(
                'نسيت كلمة المرور؟',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: auth.isBusy ? null : _submit,
            icon: auth.isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.login_rounded),
            label: Text(
              auth.isBusy ? 'جاري تسجيل الدخول...' : 'دخول إلى لوحة الإدارة',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: widget.onOpenStorefront,
            icon: const Icon(Icons.storefront_rounded, size: 17),
            label: const Text('العودة إلى الموقع الرسمي'),
          ),
        ],
      ),
    );
  }

  Widget _buildResetPasswordForm(AdminAuthService auth) {
    final result = _resetResult;
    return Form(
      key: _resetFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withAlpha(24),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_reset_rounded,
                size: 38,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'استعادة كلمة المرور',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'أدخل البريد الإلكتروني لإرسال رابط إعادة تعيين كلمة المرور عبر Firebase',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 20),
          if (result != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: result.success
                    ? const Color(0xFFECFDF5)
                    : const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: result.success
                      ? const Color(0xFFA7F3D0)
                      : const Color(0xFFFECACA),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    result.success
                        ? Icons.mark_email_read_outlined
                        : Icons.error_outline_rounded,
                    color: result.success
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      result.message,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: result.success
                            ? const Color(0xFF065F46)
                            : const Color(0xFF991B1B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: _resetEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onFieldSubmitted: (_) => _submitReset(),
            decoration: const InputDecoration(
              labelText: 'البريد الإلكتروني للمدير',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty || !text.contains('@') || !text.contains('.')) {
                return 'يرجى إدخال بريد إلكتروني صحيح';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: auth.isResetBusy ? null : _submitReset,
            icon: auth.isResetBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(
              auth.isResetBusy
                  ? 'جاري إرسال الرابط...'
                  : 'إرسال رابط إعادة التعيين',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: auth.isResetBusy ? null : _backToLoginView,
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: const Text('العودة إلى تسجيل الدخول'),
          ),
        ],
      ),
    );
  }
}
