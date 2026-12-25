/// Mimo — Ana sayfa ve alt navigasyon çubuğu.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:go_router/go_router.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        title: const Text('Mimo'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _AppLogo(),
            const SizedBox(height: AppDimens.spacingL),
            Text(
              'Hoş geldiniz!',
              style: Theme.of(context).textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spacingS),
            Text(
              'Demo modunda çalışıyor. Supabase yapılandırdığınızda gerçek özellikler aktif olacak.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spacingXl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final auth = ref.read(authNotifierProvider.notifier);
                  if (!auth.isSignedIn) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lütfen önce giriş yapın')),
                    );
                    return;
                  }
                  context.go(AppRoutes.create);
                },
                child: const Text('Yeni Not Oluştur'),
              ),
            ),
            const SizedBox(height: AppDimens.spacingM),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.go(AppRoutes.memories),
                child: const Text('Anılar'),
              ),
            ),
            const SizedBox(height: AppDimens.spacingM),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.go(AppRoutes.profile),
                child: const Text('Profil'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainBottomNav(),
    );
  }
}

/// Alt navigasyon çubuğu.
class MainBottomNav extends StatefulWidget {
  const MainBottomNav({super.key});

  @override
  State<MainBottomNav> createState() => _MainBottomNavState();
}

class _MainBottomNavState extends State<MainBottomNav> {
  int _selectedIndex = 0;

  final List<String> _routes = [
    AppRoutes.home,
    AppRoutes.create,
    AppRoutes.memories,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: (index) {
        final container = ProviderScope.containerOf(context);
        final auth = container.read(authNotifierProvider.notifier);
        // protected rotalar: index 1 (Oluştur), 2 (Anılar), 3 (Profil)
        if (!auth.isSignedIn && index != 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lütfen önce giriş yapın')),
          );
          return;
        }
        setState(() => _selectedIndex = index);
        context.go(_routes[index]);
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'Ana Sayfa',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.create_rounded),
          label: 'Oluştur',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.collections_bookmark_rounded),
          label: 'Anılar',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ],
    );
  }
}

/// Mimo logo (shared across pages).
class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.primaryPink,
        borderRadius: BorderRadius.circular(AppDimens.radiusXLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: AppDimens.shadowBlur,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'M',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
        ),
      ),
    );
  }
}
