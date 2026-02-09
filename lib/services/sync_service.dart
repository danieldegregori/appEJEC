import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'database_service.dart';
import 'api_service.dart';
import 'device_service.dart';

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final _dbService = DatabaseService.instance;
  final _apiService = ApiService();
  final _deviceService = DeviceService.instance;

  final ValueNotifier<bool> isSyncingNotifier = ValueNotifier<bool>(false);
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  void initialize() {
    debugPrint('SyncService: Initializing...');
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      debugPrint('SyncService: Connectivity changed: $results');
      if (results.any((result) => result != ConnectivityResult.none)) {
        syncPendingData();
      }
    });

    // Also run a periodic sync every 5 minutes if online
    Timer.periodic(const Duration(minutes: 5), (timer) async {
      final results = await Connectivity().checkConnectivity();
      if (results.any((result) => result != ConnectivityResult.none)) {
        syncPendingData();
      }
    });

    // Initial sync check
    syncPendingData();
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }

  Future<void> syncPendingData() async {
    if (isSyncingNotifier.value) {
      debugPrint('SyncService: Already syncing, skipping...');
      return;
    }

    isSyncingNotifier.value = true;

    try {
      debugPrint('SyncService: Checking for pending data...');
      final dispositivoId = await _deviceService.getDeviceId();

      // 1. Sync Vivientes
      final pendingVivientes = await _dbService.getPendingVivientes();
      if (pendingVivientes.isNotEmpty) {
        debugPrint(
          'SyncService: Found ${pendingVivientes.length} pending vivientes',
        );
        final loteId = 'SYNC_V_${DateTime.now().millisecondsSinceEpoch}';

        final success = await _apiService.sendVivientes(
          dispositivoId: dispositivoId,
          loteEnvio: loteId,
          data: pendingVivientes.map((v) => v.toMap()).toList(),
        );

        if (success) {
          final ids = pendingVivientes.map((v) => v.id!).toList();
          await _dbService.markAsSent(ids, loteId);
          debugPrint('SyncService: Vivientes synchronized successfully');
        } else {
          debugPrint('SyncService: Failed to sync vivientes');
        }
      }

      // 2. Sync Servidores
      final pendingServidores = await _dbService.getPendingServidores();
      if (pendingServidores.isNotEmpty) {
        debugPrint(
          'SyncService: Found ${pendingServidores.length} pending servidores',
        );
        final loteId = 'SYNC_S_${DateTime.now().millisecondsSinceEpoch}';

        final success = await _apiService.sendServidores(
          dispositivoId: dispositivoId,
          loteEnvio: loteId,
          data: pendingServidores,
        );

        if (success) {
          final ids = pendingServidores.map((s) => s['id'] as int).toList();
          await _dbService.markServidoresAsSent(ids, loteId);
          debugPrint('SyncService: Servidores synchronized successfully');
        } else {
          debugPrint('SyncService: Failed to sync servidores');
        }
      }

      if (pendingVivientes.isEmpty && pendingServidores.isEmpty) {
        debugPrint('SyncService: No pending data to sync');
      }
    } catch (e, stackTrace) {
      debugPrint('SyncService Error: $e');
      debugPrint('StackTrace: $stackTrace');
    } finally {
      isSyncingNotifier.value = false;
      debugPrint('SyncService: Finished sync cycle');
    }
  }
}
