import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'admin_session_bridge.dart';
import 'catalog_service.dart';
import 'site_content_service.dart';

enum AdminAuthStatus {
  loading,
  unauthenticated,
  unauthorized,
  authorized,
}

class PasswordResetResult {
  final bool success;
  final String message;

  const PasswordResetResult({
    required this.success,
    required this.message,
  });
}

class AdminAuthService extends ChangeNotifier {
  static final AdminAuthService _instance = AdminAuthService._internal();
  static AdminAuthService get instance => _instance;

  AdminAuthService._internal() {
    _registerBridge();
  }

  void _registerBridge() {
    AdminSessionBridge.register(
      isAuthorized: () => isAuthorized,
      actor: () => adminEmail ?? _user?.uid,
    );
  }

  AdminAuthStatus _status = AdminAuthStatus.loading;
  User? _user;
  String? _errorMessage;
  bool _isBusy = false;
  bool _isResetBusy = false;
  bool _initialized = false;
  bool _testOverrideActive = false;
  bool _migrationsTriggered = false;
  Future<bool>? _inFlightVerification;
  String? _inFlightUid;
  String? _verifiedAdminUid;
  StreamSubscription<User?>? _authSub;
  Future<void> Function(String email)? _debugResetPasswordOverride;
  String? _lastVerifyFailureMessage;
  bool _lastVerifyRevokedSession = false;

  AdminAuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _isBusy;
  bool get isResetBusy => _isResetBusy;
  bool get isAuthorized => _status == AdminAuthStatus.authorized;
  String? get adminEmail => _user?.email;

  static const String neutralResetConfirmationMessage =
      'إذا كان البريد الإلكتروني مسجلاً في النظام، فقد تم إرسال رابط إعادة تعيين كلمة المرور إليه. يرجى التحقق من البريد الوارد أو مجلد الرسائل غير المرغوب فيها.';

  Future<void> init() async {
    if (_testOverrideActive) return;

    if (Firebase.apps.isEmpty) {
      _status = AdminAuthStatus.unauthenticated;
      _initialized = true;
      notifyListeners();
      return;
    }

    if (kIsWeb) {
      try {
        await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
      } catch (e) {
        debugPrint('Auth persistence notice: $e');
      }
    }

    User? initialUser = FirebaseAuth.instance.currentUser;
    if (initialUser == null) {
      try {
        initialUser = await FirebaseAuth.instance
            .authStateChanges()
            .first
            .timeout(const Duration(seconds: 3));
      } catch (_) {
        initialUser = FirebaseAuth.instance.currentUser;
      }
    }

    if (!_initialized) {
      _initialized = true;
      _authSub = FirebaseAuth.instance.idTokenChanges().listen(
        _handleAuthUserChanged,
      );
    }

    await _handleAuthUserChanged(initialUser);
  }

  Future<void> _handleAuthUserChanged(User? user) async {
    if (_testOverrideActive) return;
    _user = user;

    if (user == null) {
      _verifiedAdminUid = null;
      _migrationsTriggered = false;
      _inFlightVerification = null;
      _inFlightUid = null;
      _status = AdminAuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    final bool keepActiveDashboard =
        _verifiedAdminUid == user.uid && _status == AdminAuthStatus.authorized;

    if (!_isBusy && !keepActiveDashboard) {
      _status = AdminAuthStatus.loading;
      notifyListeners();
    }

    final bool allowed = await _verifyAdminAuthorityDeduplicated(
      user,
      allowCachedOnTransientError: keepActiveDashboard,
    );
    if (_testOverrideActive) return;

    if (allowed) {
      _verifiedAdminUid = user.uid;
      _errorMessage = null;
      _status = AdminAuthStatus.authorized;
      SiteContentService.instance.attachAdminRevisionsListener();
      notifyListeners();
      if (!_migrationsTriggered) {
        _migrationsTriggered = true;
        await CatalogService.instance.runAdminMigrations();
      }
    } else {
      _verifiedAdminUid = null;
      _migrationsTriggered = false;
      SiteContentService.instance.detachAdminRevisionsListener();
      if (_lastVerifyRevokedSession) {
        await _clearRevokedSession();
        _errorMessage = _lastVerifyFailureMessage ??
            'انتهت صلاحية الجلسة أو تم تعطيل الحساب، يرجى تسجيل الدخول مجدداً.';
        _status = AdminAuthStatus.unauthenticated;
      } else {
        _errorMessage = _lastVerifyFailureMessage ??
            'هذا الحساب مسجل في المصادقة، لكنه لا يملك صلاحية مدير معتمدة.';
        _status = AdminAuthStatus.unauthorized;
      }
      notifyListeners();
    }
  }

  Future<void> _clearRevokedSession() async {
    _verifiedAdminUid = null;
    _user = null;
    _inFlightVerification = null;
    _inFlightUid = null;
    if (Firebase.apps.isNotEmpty) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
  }

  Future<bool> _verifyAdminAuthorityDeduplicated(
    User user, {
    bool allowCachedOnTransientError = false,
  }) {
    if (_inFlightVerification != null && _inFlightUid == user.uid) {
      return _inFlightVerification!;
    }
    _inFlightUid = user.uid;
    final future = _verifyAdminAuthority(
      user,
      allowCachedOnTransientError: allowCachedOnTransientError,
    ).whenComplete(() {
      if (_inFlightUid == user.uid) {
        _inFlightVerification = null;
        _inFlightUid = null;
      }
    });
    _inFlightVerification = future;
    return future;
  }

  bool _isHardRevocationCode(String code) {
    return code == 'user-disabled' ||
        code == 'user-token-expired' ||
        code == 'user-not-found' ||
        code == 'invalid-user-token';
  }

  Future<bool> _verifyAdminAuthority(
    User user, {
    bool allowCachedOnTransientError = false,
  }) async {
    _lastVerifyFailureMessage = null;
    _lastVerifyRevokedSession = false;
    try {
      IdTokenResult? tokenResult;
      try {
        tokenResult = await user.getIdTokenResult(!allowCachedOnTransientError);
      } on FirebaseAuthException catch (e) {
        if (_isHardRevocationCode(e.code)) {
          _lastVerifyRevokedSession = true;
          _lastVerifyFailureMessage = _mapAuthError(e.code);
          return false;
        }
        // Transient wake-up / network hiccup: inspect cached token cleanly
        tokenResult = await user.getIdTokenResult(false);
      }

      if (tokenResult.claims?['admin'] == true) {
        return true;
      }

      final adminDoc = await FirebaseFirestore.instance
          .collection('admins')
          .doc(user.uid)
          .get();
      if (!adminDoc.exists) {
        _lastVerifyFailureMessage =
            'هذا الحساب غير مسجل في قائمة المدراء المعتمدة.';
        return false;
      }

      final data = adminDoc.data();
      if (data == null) return false;
      final isActiveAdmin = data['role'] == 'admin' && data['active'] == true;
      if (!isActiveAdmin) {
        _lastVerifyFailureMessage =
            'حساب المدير غير نشط أو لا يملك صلاحية role=admin.';
      }
      return isActiveAdmin;
    } on FirebaseAuthException catch (e) {
      debugPrint('Admin auth session verification error: ${e.code}');
      if (_isHardRevocationCode(e.code)) {
        _lastVerifyRevokedSession = true;
        _lastVerifyFailureMessage = _mapAuthError(e.code);
        return false;
      }
      if (allowCachedOnTransientError && _verifiedAdminUid == user.uid) {
        return true;
      }
      return false;
    } on FirebaseException catch (e) {
      debugPrint('Admin Firestore verification notice: ${e.code}');
      if (allowCachedOnTransientError &&
          _verifiedAdminUid == user.uid &&
          (e.code == 'unavailable' ||
              e.code == 'deadline-exceeded' ||
              e.code == 'aborted')) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Admin authority verification error: $e');
      if (allowCachedOnTransientError && _verifiedAdminUid == user.uid) {
        return true;
      }
      return false;
    }
  }

  /// Validates an admin record payload strictly against expected production policy.
  static bool isValidAdminRecord(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data['role'] == 'admin' && data['active'] == true;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (_testOverrideActive) return _status == AdminAuthStatus.authorized;
    if (_isBusy) return false;

    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      _errorMessage = 'يرجى إدخال البريد الإلكتروني وكلمة المرور.';
      notifyListeners();
      return false;
    }

    if (Firebase.apps.isEmpty) {
      _errorMessage = 'تعذر الاتصال بخدمة المصادقة السحابية (Firebase).';
      notifyListeners();
      return false;
    }

    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final signedUser = credential.user;
      if (signedUser == null) {
        _errorMessage = 'تعذر إتمام تسجيل الدخول، يرجى المحاولة مجدداً.';
        _status = AdminAuthStatus.unauthenticated;
        return false;
      }

      final allowed = await _verifyAdminAuthorityDeduplicated(signedUser);
      _user = signedUser;
      if (!allowed) {
        _verifiedAdminUid = null;
        _migrationsTriggered = false;
        if (_lastVerifyRevokedSession) {
          await _clearRevokedSession();
          _errorMessage = _lastVerifyFailureMessage ??
              'انتهت صلاحية الجلسة أو تم تعطيل الحساب.';
          _status = AdminAuthStatus.unauthenticated;
        } else {
          _errorMessage = _lastVerifyFailureMessage ??
              'هذا الحساب مسجل في المصادقة، لكنه لا يملك صلاحية مدير معتمدة.';
          _status = AdminAuthStatus.unauthorized;
        }
        return false;
      }

      _verifiedAdminUid = signedUser.uid;
      _status = AdminAuthStatus.authorized;
      SiteContentService.instance.attachAdminRevisionsListener();
      if (!_migrationsTriggered) {
        _migrationsTriggered = true;
        await CatalogService.instance.runAdminMigrations();
      }
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ غير متوقع أثناء تسجيل الدخول.';
      debugPrint('Admin login error: $e');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<PasswordResetResult> sendPasswordResetEmail({
    required String email,
  }) async {
    if (_isResetBusy) {
      return const PasswordResetResult(
        success: false,
        message: 'جاري إرسال طلب إعادة التعيين بالفعل، يرجى الانتظار.',
      );
    }

    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty ||
        !cleanEmail.contains('@') ||
        !cleanEmail.contains('.')) {
      return const PasswordResetResult(
        success: false,
        message: 'يرجى إدخال بريد إلكتروني صحيح.',
      );
    }

    if (Firebase.apps.isEmpty && _debugResetPasswordOverride == null) {
      return const PasswordResetResult(
        success: false,
        message: 'تعذر الاتصال بخدمة المصادقة السحابية (Firebase).',
      );
    }

    _isResetBusy = true;
    notifyListeners();

    try {
      if (_debugResetPasswordOverride != null) {
        await _debugResetPasswordOverride!(cleanEmail);
      } else {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: cleanEmail);
      }
      return const PasswordResetResult(
        success: true,
        message: neutralResetConfirmationMessage,
      );
    } on FirebaseAuthException catch (e) {
      // Security: never disclose whether an email address is registered
      if (e.code == 'user-not-found') {
        return const PasswordResetResult(
          success: true,
          message: neutralResetConfirmationMessage,
        );
      }
      return PasswordResetResult(
        success: false,
        message: _mapResetError(e.code),
      );
    } catch (e) {
      debugPrint('Password reset error: $e');
      return const PasswordResetResult(
        success: false,
        message: 'تعذر إرسال رابط إعادة التعيين، يرجى التحقق من الاتصال والمحاولة مجدداً.',
      );
    } finally {
      _isResetBusy = false;
      notifyListeners();
    }
  }

  String _mapResetError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'too-many-requests':
        return 'تم إرسال عدة طلبات متتالية، يرجى الانتظار قليلاً ثم إعادة المحاولة.';
      case 'network-request-failed':
        return 'تعذر الاتصال بالإنترنت، يرجى التحقق من الشبكة والمحاولة مجدداً.';
      default:
        return 'تعذر معالجة طلب إعادة تعيين كلمة المرور حالياً، يرجى المحاولة لاحقاً.';
    }
  }

  Future<void> signOut() async {
    _errorMessage = null;
    _verifiedAdminUid = null;
    _migrationsTriggered = false;
    _inFlightVerification = null;
    _inFlightUid = null;
    _isBusy = false;
    _isResetBusy = false;
    _lastVerifyFailureMessage = null;
    _lastVerifyRevokedSession = false;
    SiteContentService.instance.detachAdminRevisionsListener();
    if (_testOverrideActive) {
      _user = null;
      _status = AdminAuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    if (Firebase.apps.isNotEmpty) {
      await FirebaseAuth.instance.signOut();
    }
    _user = null;
    _status = AdminAuthStatus.unauthenticated;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب من لوحة Firebase.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 'too-many-requests':
        return 'تم حظر المحاولات مؤقتاً لكثرة المحاولات الخاطئة، انتظر قليلاً ثم أعد المحاولة.';
      case 'network-request-failed':
        return 'تعذر الاتصال بالإنترنت، يرجى التحقق من الشبكة.';
      default:
        return 'تعذر تسجيل الدخول ($code).';
    }
  }

  @visibleForTesting
  void debugSetTestState({
    required AdminAuthStatus status,
    String? errorMessage,
  }) {
    _registerBridge();
    _testOverrideActive = true;
    _status = status;
    _errorMessage = errorMessage;
    _isBusy = false;
    notifyListeners();
  }

  @visibleForTesting
  void debugSetResetPasswordOverride(
    Future<void> Function(String email)? handler,
  ) {
    _debugResetPasswordOverride = handler;
  }

  @visibleForTesting
  void debugResetTestOverride() {
    _testOverrideActive = false;
    _verifiedAdminUid = null;
    _migrationsTriggered = false;
    _debugResetPasswordOverride = null;
    _lastVerifyFailureMessage = null;
    _lastVerifyRevokedSession = false;
    _user = null;
    _status = AdminAuthStatus.unauthenticated;
    _errorMessage = null;
    _isBusy = false;
    _isResetBusy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
