/// Mimo — Uygulama rotaları (GoRouter).
/// StatefulShellRoute.indexedStack ile 4 sekme (shell) + /create ve /note/:id tam ekran.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/core/components/mimo_bottom_nav.dart';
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
      if (!SupabaseService.isInitialized &&
          state.matchedLocation == AppRoutes.splash) {
        return AppRoutes.welcome;
      }
      final isAuthenticated =
          SupabaseService.isInitialized && _supabase.auth.currentUser != null;
      final isAuthRoute = _authRoutes.contains(state.matchedLocation);
      final isInvitationRoute = state.matchedLocation.startsWith(
        '/invitation/',
      );
      final isProtectedRoute =
          _protectedRoutes.contains(state.matchedLocation) || isInvitationRoute;

      // Kimliği doğrulanmamış kullanıcı sadece auth rotalarına ve splash'a girebilir.
      if (!isAuthenticated && isProtectedRoute) {
        final invitationCode = state.pathParameters['code'];
        if (invitationCode != null && invitationCode.isNotEmpty) {
          return '$AppRoutes/login?invite=$invitationCode';
        }
        return AppRoutes.welcome;
      }

      // Kimliği doğrulanmış kullanıcı auth rotasındaysa splash'a yönlendirilir.
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.splash;
      }

      return null;
    },
    routes: [
      // --- Auth & onboarding (shell dışı) ---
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
        path: AppRoutes.invitation,
        name: 'invitation',
        builder: (context, state) => const InvitationConfirmScreen(),
      ),
      GoRoute(
        path: AppRoutes.connectionSuccess,
        name: 'connection-success',
        builder: (context, state) => const ConnectionSuccessScreen(),
      ),

      // --- Shell (alt navigasyonlu bölüm) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MimoShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.memories,
                name: 'memories',
                builder: (context, state) => const MemoriesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.connectFriend,
                name: 'connect-friend',
                builder: (context, state) => const ConnectFriendScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // --- Tam ekran rotalar (shell dışı, alt bar yok) ---
      GoRoute(
        path: AppRoutes.create,
        name: 'create',
        builder: (context, state) {
          final recipientId = state.uri.queryParameters['recipientId'];
          return NoteEditorPage(recipientId: recipientId);
        },
      ),
      GoRoute(
        path: AppRoutes.noteDetail,
        name: 'note-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return NoteDetailPage(noteId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.pairing,
        name: 'pairing',
        builder: (context, state) => const ConnectFriendScreen(),
      ),
    ],
  );
}

/// MimoShell — StatefulShellRoute'ın shell widget'ı.
/// Alt navigasyon çubuğu + "Çiz" floating butonunu içerir.
class MimoShell extends StatelessWidget {
  const MimoShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: MimoBottomNav(
        selectedIndex: navigationShell.currentIndex,
        onSelect: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
      floatingActionButton: MimoCreateFab(
        onPressed: () {
          navigationShell.goBranch(0);
          context.go(AppRoutes.create);
        },
      ),
      floatingActionButtonLocation: _RaisedCenterDockedFabLocation(),
    );
  }
}

class _RaisedCenterDockedFabLocation extends FloatingActionButtonLocation {
  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    return FloatingActionButtonLocation.centerDocked
        .getOffset(scaffoldGeometry)
        .translate(0, -10);
  }
}
