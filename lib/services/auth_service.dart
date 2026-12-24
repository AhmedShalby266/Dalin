// DALIN-HOME-V11: Firebase Auth + Google Sign-In service with safe init & clear error messages (2026-12-19).
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  StreamSubscription<User?>? _authSub;
  bool _initialized = false;
  bool _googleInitialized = false;
  bool _busy = false;
  String? _initError;

  bool get isReady => _initialized;
  bool get isBusy => _busy;
  String? get initError => _initError;
  User? get user => _initialized ? FirebaseAuth.instance.currentUser : null;
  bool get isSignedIn => user != null;

  /// Safe startup initialization: never crashes the app if Firebase config is missing.
  Future<void> init() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _initialized = true;
      _initError = null;
      await _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((_) {
        notifyListeners();
      });
      notifyListeners();
    } catch (e) {
      _initialized = false;
      _initError = e.toString();
      notifyListeners();
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  /// Signs in with Google and links to Firebase Auth.
  /// Returns null on success or user cancellation, or a user-facing error message.
  Future<String?> signInWithGoogle({required bool ar}) async {
    if (_busy) return null;
    _busy = true;
    notifyListeners();

    try {
      if (!_initialized) {
        await init();
      }
      if (!_initialized) {
        final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
        return ar
            ? (isIOS
                ? 'تعذّر تهيئة Firebase على iOS. تأكد من إضافة ملف GoogleService-Info.plist في Xcode.'
                : 'تعذّر تهيئة Firebase. تأكد من وجود google-services.json وتفعيل إضافة google-services في Gradle.')
            : (isIOS
                ? 'Firebase failed to initialize on iOS. Check GoogleService-Info.plist in Xcode.'
                : 'Firebase failed to initialize. Check google-services.json and Gradle setup.');
      }

      await _ensureGoogleInitialized();
      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final authz = await googleUser.authorizationClient
          .authorizationForScopes(const ['email', 'profile']);

      if (googleAuth.idToken == null && authz?.accessToken == null) {
        return ar
            ? 'لم يتم استلام رمز التحقق من جوجل. تأكد من تفعيل Google في Firebase Authentication.'
            : 'Missing Google auth token. Ensure Google Sign-In is enabled in Firebase Authentication.';
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: authz?.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
      return null;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      return ar
          ? 'تعذّر تسجيل الدخول بحساب جوجل (${e.code.name}).'
          : 'Google sign-in failed (${e.code.name}).';
    } on PlatformException catch (e) {
      final msg = '${e.code} ${e.message ?? ''}'.toLowerCase();
      if (msg.contains('10') || msg.contains('developer_error')) {
        return ar
            ? 'خطأ إعدادات (ApiException 10): تأكد من إضافة SHA-1 في Firebase وتحميل أحدث ملف google-services.json.'
            : 'Configuration error (ApiException 10): verify SHA-1 in Firebase and download the latest google-services.json.';
      }
      if (msg.contains('7') || msg.contains('network')) {
        return ar
            ? 'لا يوجد اتصال بالإنترنت. تحقق من الشبكة وحاول مرة أخرى.'
            : 'No internet connection. Please check your network and try again.';
      }
      return ar
          ? 'تعذّر تسجيل الدخول بحساب جوجل (${e.code}).'
          : 'Google sign-in failed (${e.code}).';
    } on FirebaseAuthException catch (e) {
      return ar
          ? 'تعذّر إتمام الدخول في Firebase (${e.code}).'
          : 'Firebase sign-in failed (${e.code}).';
    } catch (_) {
      return ar
          ? 'حدث خطأ غير متوقع أثناء تسجيل الدخول. حاول مرة أخرى.'
          : 'Unexpected error during sign-in. Please try again.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Signs out from both Google and Firebase cleanly.
  Future<void> signOut() async {
    if (_busy) return;
    _busy = true;
    notifyListeners();
    try {
      if (_googleInitialized) {
        try {
          await _googleSignIn.signOut();
        } catch (_) {}
      }
      if (_initialized) {
        await FirebaseAuth.instance.signOut();
      }
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
