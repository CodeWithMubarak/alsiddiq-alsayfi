import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'catalog_service.dart';

enum AdminAuthStatus {
  loading,
  unauthenticated,
  unauthorized,
  authorized,
}

class AdminAuthService extends ChangeNotifier {
  static final AdminAuthService _instance = AdminAuthService._internal();
  static AdminAuthService get instance => _instance;

  AdminAuthService._internal();

  AdminAuthStatus _status = AdminAuthStatus.loading;
  User? _user;
  String? _errorMessage;
  bool _isBusy = false;
  bool _initialized = false;
  bool _testOverrideActive = false;
  bool _migrationsTriggered = false;
  Future<bool>? _inFlightVerification;
  String? _inFlightUid;
  StreamSubscription<User?>? _authSub;

  AdminAuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _isBusy;
  bool get isAuthorized => _status == AdminAuthStatus.authorized;
  String? get adminEmail => _user?.email;

  Future<void> init() async {
    if (_testOverrideActive) return;

    if (Firebase.apps.isEmpty) {
      _status = AdminAuthStatus.unauthenticated;
      _initialized = true;
      notifyListeners();
      return;
    }

    if (!_initialized) {
      _initialized = true;
      _authSub = FirebaseAuth.instance.idTokenChanges().listen(
        _handleAuthUserChanged,
      );
    }

    await _handleAuthUserChanged(FirebaseAuth.instance.currentUser);
  }

  Future<void> _handleAuthUserChanged(User? user) async {
    if (_testOverrideActive) return;
    _user = user;

    if (user == null) {
      _migrationsTriggered = false;
      _inFlightVerification = null;
      _inFlightUid = null;
      _status = AdminAuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    if (!_isBusy) {
      _status = AdminAuthStatus.loading;
      notifyListeners();
    }

    final bool allowed = await _verifyAdminAuthorityDeduplicated(user);
    if (_testOverrideActive) return;

    if (allowed) {
      _errorMessage = null;
      _status = AdminAuthStatus.authorized;
      notifyListeners();
      if (!_migrationsTriggered) {
        _migrationsTriggered = true;
        await CatalogService.instance.runAdminMigrations();
      }
    } else {
      _migrationsTriggered = false;
      _errorMessage =
          'هذا الحساب مسجل في المصادقة، لكنه لا يملك صلاحية مدير معتمدة.';
      _status = AdminAuthStatus.unauthorized;
      notifyListeners();
    }
  }

  Future<bool> _verifyAdminAuthorityDeduplicated(User user) {
    if (_inFlightVerification != null && _inFlightUid == user.uid) {
      return _inFlightVerification!;
    }
    _inFlightUid = user.uid;
    final future = _verifyAdminAuthority(user).whenComplete(() {
      if (_inFlightUid == user.uid) {
        _inFlightVerification = null;
        _inFlightUid = null;
      }
    });
    _inFlightVerification = future;
    return future;
  }

  Future<bool> _verifyAdminAuthority(User user) async {
    try {
      final tokenResult = await user.getIdTokenResult(true);
      if (tokenResult.claims?['admin'] == true) {
        return true;
      }

      final adminDoc = await FirebaseFirestore.instance
          .collection('admins')
          .doc(user.uid)
          .get();
      if (!adminDoc.exists) return false;

      final data = adminDoc.data();
      if (data == null) return false;
      return data['role'] == 'admin' && data['active'] == true;
    } catch (e) {
      debugPrint('Admin authority verification error: $e');
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (_testOverrideActive) return _status == AdminAuthStatus.authorized;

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
        _migrationsTriggered = false;
        _errorMessage =
            'هذا الحساب مسجل في المصادقة، لكنه لا يملك صلاحية مدير معتمدة.';
        _status = AdminAuthStatus.unauthorized;
        return false;
      }

      _status = AdminAuthStatus.authorized;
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

  Future<void> signOut() async {
    _errorMessage = null;
    _migrationsTriggered = false;
    _inFlightVerification = null;
    _inFlightUid = null;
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
    _testOverrideActive = true;
    _status = status;
    _errorMessage = errorMessage;
    _isBusy = false;
    notifyListeners();
  }

  @visibleForTesting
  void debugResetTestOverride() {
    _testOverrideActive = false;
    _migrationsTriggered = false;
    _status = AdminAuthStatus.unauthenticated;
    _errorMessage = null;
    _isBusy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
