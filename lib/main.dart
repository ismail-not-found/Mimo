import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/routing/app_router.dart';
import 'package:mimo/core/services/notification_service.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase'i başlat (placeholder değerler ile, kullanıcı kendi credentials'ını ekleyecek)
  try {
    await SupabaseService.initialize();
  } catch (e) {
    debugPrint('⚠️ Supabase initialization failed: $e');
  }

  // Push notification'ı başlat (placeholder)
  try {
    await NotificationService().initialize();
  } catch (e) {
    debugPrint('⚠️ NotificationService initialization failed: $e');
  }

  runApp(const ProviderScope(child: MimoApp()));
}

class MimoApp extends StatelessWidget {
  const MimoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: AppRouter.router,
    );
  }
}
