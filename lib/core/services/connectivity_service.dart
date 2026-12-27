/// Mimo — İnternet bağlantısı izleme servisi.
/// connectivity_plus ile cihazın online/offline durumunu takip eder.
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:mimo/core/services/offline_queue_service.dart';

/// Cihazın internete bağlı olup olmadığını izleyen servis.
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  final ValueNotifier<bool> isOnline = ValueNotifier<bool>(true);

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Dinlemeyi başlatır. Uygulama başlatılında çağrılmalı.
  Future<void> startListening() async {
    final results = await _connectivity.checkConnectivity();
    _updateStatus(results);

    _subscription = _connectivity.onConnectivityChanged.listen(_updateStatus);
  }

  /// Dinlemeyi durdurur.
  Future<void> stopListening() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  void _updateStatus(List<ConnectivityResult> results) {
    // Herhangi bir sonuç 'none' değilse ve en az biri mobil/wifi/ethernet ise online
    final hasInternet = results.any(
      (r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet,
    );
    final wasOnline = isOnline.value;
    isOnline.value = hasInternet;
    if (!wasOnline && hasInternet) {
      unawaited(OfflineQueueService.instance.retryPending());
    }
  }

  @override
  String toString() => 'ConnectivityService(isOnline: ${isOnline.value})';
}
