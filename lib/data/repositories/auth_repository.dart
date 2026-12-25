library auth_repository;

/// Mimo — Auth repository.
import 'package:mimo/data/datasources/auth_remote.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepository(this._remote);

  Future<void> signUp({required String email, required String password}) async {
    await _remote.signUp(email: email, password: password);
  }

  Future<void> signIn({required String email, required String password}) async {
    await _remote.signIn(email: email, password: password);
  }

  Future<void> signOut() async {
    await _remote.signOut();
  }

  /// Şifre sıfırlama bağlantısı gönderir (Supabase Auth).
  Future<void> resetPassword({required String email}) async {
    await _remote.client.auth.resetPasswordForEmail(email);
  }

  String? get currentUserId => _remote.currentUser?.id;
  String? get currentUserEmail => _remote.currentUser?.email;
  User? get currentUser => _remote.currentUser;

  Stream<bool> get isSignedInStream =>
      _remote.authStateChanges.map((event) => event.session != null);

  Stream<AuthState> get authStateChanges => _remote.authStateChanges;
}
