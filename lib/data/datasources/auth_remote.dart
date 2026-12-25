library auth_remote;

/// Mimo — Auth remote datasource (Supabase Auth).
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mimo/core/services/supabase_service.dart';

class AuthRemoteDataSource {
  final SupabaseService _supabase = SupabaseService();

  /// E-posta ve şifre ile kayıt olur.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _supabase.client.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// E-posta ve şifre ile giriş yapar.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Çıkış yapar.
  Future<void> signOut() async {
    await _supabase.client.auth.signOut();
  }

  /// Mevcut oturumu döndürür (refresh için).
  User? get currentUser => _supabase.client.auth.currentUser;

  /// Auth durum akışı.
  Stream<AuthState> get authStateChanges =>
      _supabase.client.auth.onAuthStateChange;

  /// Supabase client erişimi.
  SupabaseClient get client => _supabase.client;
}
