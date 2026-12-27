library auth_provider;

/// Mimo — Auth state management (Riverpod).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/core/services/offline_queue_service.dart';
import 'package:mimo/data/datasources/auth_remote.dart';
import 'package:mimo/data/datasources/invitation_remote.dart';
import 'package:mimo/data/datasources/profile_remote.dart';
import 'package:mimo/data/datasources/relationship_remote.dart';
import 'package:mimo/data/models/profile.dart';
import 'package:mimo/data/repositories/auth_repository.dart';
import 'package:mimo/data/repositories/profile_repository.dart';
import 'package:mimo/data/repositories/pairing_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Kimlik doğrulama durum snapshot'ı.
class AuthState {
  final bool isLoading;
  final bool isSignedIn;
  final User? user;
  final Profile? profile;
  final String? error;

  const AuthState._({
    this.isLoading = false,
    this.isSignedIn = false,
    this.user,
    this.profile,
    this.error,
  });

  factory AuthState.initial() => const AuthState._();
  factory AuthState.loading() => const AuthState._(isLoading: true);

  factory AuthState.authenticated({
    required User user,
    required Profile? profile,
  }) => AuthState._(isSignedIn: true, user: user, profile: profile);

  factory AuthState.unauthenticated() => const AuthState._();

  factory AuthState.error(String message) => AuthState._(error: message);
}

/// Giriş/çıkış/kayıt ve oturum durumu notifier'ı.
class AuthNotifier extends StateNotifier<AsyncValue<AuthState>> {
  final AuthRepository _repository;
  StreamSubscription? _subscription;
  Timer? _refreshTimer;

  AuthNotifier(this._repository) : super(AsyncValue.data(AuthState.initial())) {
    _listenToAuthChanges();
    _startTokenRefreshTimer();
  }

  void _listenToAuthChanges() {
    if (!SupabaseService.isInitialized) return;

    _subscription = _repository.authStateChanges.listen((event) async {
      final session = event.session;
      if (session == null) {
        state = AsyncValue.data(AuthState.unauthenticated());
        return;
      }

      final user = session.user;
      try {
        final profile = await ProfileRepository(ProfileRemoteDataSource())
            .getProfile(user.id);
        state = AsyncValue.data(
          AuthState.authenticated(user: user, profile: profile),
        );
      } catch (_) {
        state = AsyncValue.data(
          AuthState.authenticated(user: user, profile: null),
        );
      }
      unawaited(OfflineQueueService.instance.retryPending());
    });
  }

  /// Token'ı perikodik olarak yenileyen timer'ı başlatır (her 4 dakikada bir).
  void _startTokenRefreshTimer() {
    _stopTokenRefreshTimer();
    _refreshTimer = Timer.periodic(const Duration(minutes: 4), (_) async {
      if (!SupabaseService.isInitialized) return;
      final isValid = SupabaseService().isSessionValid;
      if (!isValid) {
        final refreshed = await SupabaseService().refreshAuthSession();
        if (!refreshed) {
          // Yenileme başarısız oldu, oturumu temizle
          signOut();
        }
      }
    });
  }

  /// Token yenileme timer'ını durdurur.
  void _stopTokenRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  User? get currentUser => state.value?.user;
  Profile? get currentProfile => state.value?.profile;
  bool get isSignedIn => state.value?.isSignedIn ?? false;
  bool get isLoading => state.value?.isLoading ?? false;
  String? get error => state.value?.error;
  String? get currentUserId => state.value?.user?.id;
  bool get onboardingCompleted =>
      state.value?.profile?.onboardingCompleted ?? false;

  /// JWT süresi dolmuş veya oturum geçersizse kullanıcıyı temizler ve net mesaj gösterir.
  bool _handleAuthException(AuthException e) {
    final msg = e.message.toLowerCase();
    final isExpired =
        msg.contains('jwt expired') ||
        msg.contains('pgrst303') ||
        msg.contains('unauthorized') ||
        msg.contains('invalid jwt') ||
        msg.contains('token expired');

    if (isExpired) {
      state = AsyncValue.data(
        AuthState.error(
          'Oturumunuzun süresi doldu. Lütfen tekrar giriş yapın.',
        ),
      );
      // Oturumu temizle
      signOut();
      return true;
    }
    return false;
  }

  /// E-posta/şifre ile giriş yapar. Başarılı olunca true döner.
  Future<bool> signIn({required String email, required String password}) async {
    if (!_isSupabaseReady()) return false;
    state = AsyncValue.data(AuthState.loading());
    try {
      await _repository.signIn(email: email, password: password);
      final user = _repository.currentUser;
      if (user != null) {
        try {
          final profile = await ProfileRepository(ProfileRemoteDataSource())
              .getProfile(user.id);
          state = AsyncValue.data(
            AuthState.authenticated(user: user, profile: profile),
          );
        } catch (_) {
          state = AsyncValue.data(
            AuthState.authenticated(user: user, profile: null),
          );
        }
        unawaited(OfflineQueueService.instance.retryPending());
      }
      return true;
    } on AuthException catch (e) {
      if (_handleAuthException(e)) return false;
      state = AsyncValue.data(AuthState.error(e.message));
      return false;
    } catch (e) {
      state = AsyncValue.data(AuthState.error(e.toString()));
      return false;
    }
  }

  /// E-posta/şifre ile kayıt olur. Başarılı olunca true döner.
  Future<bool> signUp({required String email, required String password}) async {
    if (!_isSupabaseReady()) return false;
    state = AsyncValue.data(AuthState.loading());
    try {
      await _repository.signUp(email: email, password: password);
      final user = _repository.currentUser;
      if (user != null) {
        try {
          final profile = await ProfileRepository(ProfileRemoteDataSource())
              .getProfile(user.id);
          state = AsyncValue.data(
            AuthState.authenticated(user: user, profile: profile),
          );
        } catch (_) {
          state = AsyncValue.data(
            AuthState.authenticated(user: user, profile: null),
          );
        }
        unawaited(OfflineQueueService.instance.retryPending());
        return true;
      } else {
        // Email confirmation gerekli (Supabase email confirmation açık ise)
        state = AsyncValue.data(
          AuthState.error(
            'Kayıt oluşturuldu. Lütfen e-posta adresinizi onaylayın ve giriş yapın.',
          ),
        );
        return false;
      }
    } on AuthException catch (e) {
      if (_handleAuthException(e)) return false;
      state = AsyncValue.data(AuthState.error(e.message));
      return false;
    } catch (e) {
      state = AsyncValue.data(AuthState.error(e.toString()));
      return false;
    }
  }

  /// Oturumu kapatır.
  Future<void> signOut() async {
    if (!_isSupabaseReady()) return;
    state = AsyncValue.data(AuthState.loading());
    try {
      await _repository.signOut();
      state = AsyncValue.data(AuthState.initial());
    } catch (e) {
      state = AsyncValue.data(AuthState.error(e.toString()));
    }
  }

  /// Şifre sıfırlama bağlantısı gönderir.
  Future<void> resetPassword({required String email}) async {
    if (!_isSupabaseReady()) return;
    state = AsyncValue.data(AuthState.loading());
    try {
      await _repository.resetPassword(email: email);
      state = AsyncValue.data(AuthState.initial());
    } on AuthException catch (e) {
      if (_handleAuthException(e)) return;
      state = AsyncValue.data(AuthState.error(e.message));
    } catch (e) {
      state = AsyncValue.data(AuthState.error(e.toString()));
    }
  }

  Future<bool> updateNickname(String nickname) async {
    final current = state.value;
    final user = current?.user;
    final existingProfile = current?.profile;
    if (user == null || existingProfile == null) return false;
    final normalized = nickname.trim();
    if (normalized.length < 2 || normalized.length > 30) return false;
    try {
      final profile = await ProfileRepository(ProfileRemoteDataSource())
          .updateProfile(id: user.id, nickname: normalized);
      state = AsyncValue.data(
        AuthState.authenticated(user: user, profile: profile),
      );
      return true;
    } catch (e) {
      state = AsyncValue.data(
        AuthState.authenticated(user: user, profile: existingProfile),
      );
      return false;
    }
  }

  Future<void> refreshProfile() async {
    final user = currentUser;
    if (user == null) return;
    try {
      final profile = await ProfileRepository(ProfileRemoteDataSource())
          .getProfile(user.id);
      state = AsyncValue.data(
        AuthState.authenticated(user: user, profile: profile),
      );
    } catch (_) {
      state = AsyncValue.data(
        AuthState.authenticated(user: user, profile: null),
      );
    }
  }

  @override
  void dispose() {
    _stopTokenRefreshTimer();
    _subscription?.cancel();
    super.dispose();
  }

  /// Supabase yapılandırılmış mı? Değilse kullanıcıya anlaşılır bir hata mesajı döner.
  bool _isSupabaseReady() {
    if (SupabaseService.isInitialized) return true;
    state = AsyncValue.data(
      AuthState.error(
        'Supabase yapılandırması geçersiz. Proje URL’sini ve publishable key değerini kontrol edip uygulamayı yeniden başlatın.',
      ),
    );
    return false;
  }
}

// --- Providers ---

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(AuthRemoteDataSource());
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ProfileRemoteDataSource());
});

final pairingRepositoryProvider = Provider<PairingRepository>((ref) {
  return PairingRepository(
    relationshipRemote: RelationshipRemoteDataSource(),
    invitationRemote: InvitationRemoteDataSource(),
  );
});

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AuthState>>((ref) {
      return AuthNotifier(ref.watch(authRepositoryProvider));
    });

/// Mevcut kullanıcı ID'si provider'ı (profile_page'da kullanılır).
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authNotifierProvider).value?.user?.id;
});
