import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/core/services/connectivity_service.dart';
import 'package:mimo/core/services/notification_service.dart';
import 'package:mimo/core/services/offline_queue_service.dart';
import 'package:mimo/core/services/supabase_service.dart';
import 'package:mimo/core/theme/app_theme.dart';
import 'package:mimo/core/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');

  // Hive'i başlat (offline kuyruk için)
  await Hive.initFlutter();
  await Hive.openBox('remember_me');

  // Offline kuyruğu servisini başlat
  await OfflineQueueService.instance.init();

  // Supabase'i başlat (placeholder değerle
  //r ile, kullanıcı kendi credentials'ını ekleyecek)
  try {
    await SupabaseService.initialize();
  } on SupabaseConfigMissingException catch (e) {
    debugPrint('❌ $e');
  } catch (e) {
    debugPrint('⚠️ Supabase initialization failed: $e');
  }

  // Push notification'ı başlat (placeholder)
  try {
    await NotificationService().initialize();
  } catch (e) {
    debugPrint('⚠️ NotificationService initialization failed: $e');
  }

  // İnternet bağlantısını izlemeye başla
  await ConnectivityService.instance.startListening();

  // Uygulama başlatılında bekleyen notları tekrar dene
  if (ConnectivityService.instance.isOnline.value) {
    await OfflineQueueService.instance.retryPending();
  }

  // Ekran yönünü hem dikey hem yataya izin ver
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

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
