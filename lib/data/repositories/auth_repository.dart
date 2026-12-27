library auth_repository;

/// Mimo — Auth repository.
/// Supabase Auth çağrılarını sarmalayan, hataları merkezi olarak yöneten repository.
import 'package:mimo/data/datasources/auth_remote.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepository(this._remote);

  /// E-posta/şifre ile kayıt olur.
  Future<void> signUp({required String email, required String password}) async {
    try {
      await _remote.signUp(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Kayıt sırasında beklenmeyen hata: $e');
    }
  }

  /// E-posta/şifre ile giriş yapar.
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _remote.signIn(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Giriş sırasında beklenmeyen hata: $e');
    }
  }

  /// Oturumu kapatır.
  Future<void> signOut() async {
    try {
      await _remote.signOut();
    } catch (e) {
      throw Exception('Çıkış sırasında beklenmeyen hata: $e');
    }
  }

  /// Şifre sıfırlama bağlantısı gönderir (Supabase Auth).
  Future<void> resetPassword({required String email}) async {
    try {
      await _remote.client.auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      throw Exception('Şifre sıfırlama sırasında beklenmeyen hata: $e');
    }
  }

  String? get currentUserId => _remote.currentUser?.id;
  String? get currentUserEmail => _remote.currentUser?.email;
  User? get currentUser => _remote.currentUser;

  Stream<bool> get isSignedInStream =>
      _remote.authStateChanges.map((event) => event.session != null);

  Stream<AuthState> get authStateChanges => _remote.authStateChanges;
}
