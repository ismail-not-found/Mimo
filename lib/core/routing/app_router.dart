/// Mimo — Uygulama rotaları (GoRouter).
/// Auth-aware routing ile korumalı erişim ve onboarding akışı.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/features/authentication/screens/connection_success_screen.dart';
import 'package:mimo/features/authentication/screens/connect_friend_screen.dart';
import 'package:mimo/features/authentication/screens/forgot_password_screen.dart';
import 'package:mimo/features/authentication/screens/invitation_confirm_screen.dart';
import 'package:mimo/features/authentication/screens/login_screen.dart';
import 'package:mimo/features/authentication/screens/profile_setup_screen.dart';
import 'package:mimo/features/authentication/screens/register_screen.dart';
import 'package:mimo/features/authentication/screens/splash_screen.dart';
import 'package:mimo/features/authentication/screens/welcome_screen.dart';
import 'package:mimo/features/home/home_page.dart';
import 'package:mimo/features/memories/memories_page.dart';
import 'package:mimo/features/memories/note_detail_page.dart';
import 'package:mimo/features/note_editor/note_editor_page.dart';
import 'package:mimo/features/pairing/pairing_page.dart';
import 'package:mimo/features/profile/profile_page.dart';

/// Kimlik doğrulama gerektiren rota yolları.
const List<String> _protectedRoutes = [
  AppRoutes.home,
  AppRoutes.create,
  AppRoutes.memories,
  AppRoutes.profile,
  AppRoutes.pairing,
  AppRoutes.profileSetup,
  AppRoutes.connectFriend,
];

/// Kimlik doğrulaması gerektirmeyen (herkese açık) rota yolları.
const List<String> _authRoutes = [
  AppRoutes.welcome,
  AppRoutes.register,
  AppRoutes.login,
  AppRoutes.forgotPassword,
];

/// GoRouter yapılandırması.
/// [SupabaseService] üzerinden auth state'e bağlı rota koruması yapılır.
class AppRouter {
  AppRouter._();

  static final _supabase = SupabaseService();

  static GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = _supabase.auth.currentUser != null;
      final isAuthRoute = _authRoutes.contains(state.matchedLocation);
      final isSplash = state.matchedLocation == AppRoutes.splash;

      // Kimliği doğrulanmamış kullanıcı sadece auth rotalarına ve splash'a girebilir.
      // Davet bağlantısıyla gelen kullanıcının kodunu kaybetmemesi için invite query
      // parametresiyle login'e yönlendirilir.
      if (!isAuthenticated && !isAuthRoute && !isSplash) {
        final invitationCode = state.pathParameters['code'];
        if (invitationCode != null && invitationCode.isNotEmpty) {
          return '$AppRoutes.login?invite=$invitationCode';
        }
        return AppRoutes.welcome;
      }

      // Kimliği doğrulanmış kullanıcı auth rotasındaysa splash'a yönlendirilir
      // (splash profil/ilişki durumuna göre doğru ekrana götürür).
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.splash;
      }

      return null;
    },
    routes: [
      // --- Auth & onboarding ---
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        name: 'profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.connectFriend,
        name: 'connect-friend',
        builder: (context, state) => const ConnectFriendScreen(),
      ),
      GoRoute(
        path: AppRoutes.invitation,
        name: 'invitation',
        builder: (context, state) => const InvitationConfirmScreen(),
      ),
      GoRoute(
        path: AppRoutes.connectionSuccess,
        name: 'connection-success',
        builder: (context, state) => const ConnectionSuccessScreen(),
      ),

      // --- Main app (protected) ---
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.create,
        name: 'create',
        builder: (context, state) {
          final recipientId = state.uri.queryParameters['recipientId'];
          return NoteEditorPage(recipientId: recipientId);
        },
      ),
      GoRoute(
        path: AppRoutes.memories,
        name: 'memories',
        builder: (context, state) => const MemoriesPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.pairing,
        name: 'pairing',
        builder: (context, state) => const PairingPage(),
      ),
      GoRoute(
        path: AppRoutes.noteDetail,
        name: 'note-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return NoteDetailPage(noteId: id);
        },
      ),
    ],
  );
}

/// Mimo — rota sabitleri (tek kaynak).
class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String register = '/register';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String profileSetup = '/profile-setup';
  static const String connectFriend = '/connect-friend';
  static const String invitation = '/invitation/:code';
  static const String connectionSuccess = '/connection-success';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String create = '/create';
  static const String memories = '/memories';
  static const String profile = '/profile';
  static const String pairing = '/pairing';
  static const String noteDetail = '/note/:id';
}
