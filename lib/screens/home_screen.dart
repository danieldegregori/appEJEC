import 'package:flutter/material.dart';
import 'package:app_ejec/models/viviente.dart';
import 'package:app_ejec/services/database_service.dart';
import 'package:app_ejec/services/csv_service.dart';
import 'package:app_ejec/services/email_service.dart';
import 'package:app_ejec/screens/registration_form_screen.dart';
import 'package:app_ejec/screens/vivientes_list_screen.dart';
import 'package:app_ejec/screens/servidores_list_screen.dart';
import 'package:app_ejec/services/sync_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _dbService = DatabaseService.instance;
  final _csvService = CsvService();
  final _emailService = EmailService();
  int _pendingCount = 0;
  int _totalCount = 0;
  int _servidoresCount = 0;
  bool _isLoading = false;
  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _loadCounts();
    _checkConnectivity();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      if (mounted) {
        setState(() {
          _isOnline = results.any(
            (result) => result != ConnectivityResult.none,
          );
        });
        if (_isOnline) {
          _loadCounts();
          SyncService().syncPendingData();
        }
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    if (mounted) {
      setState(() {
        _isOnline = results.any((result) => result != ConnectivityResult.none);
      });
    }
  }

  Future<void> _loadCounts() async {
    final pending = await _dbService.getCountByEstado('PENDIENTE_ENVIO');
    final total = await _dbService.getAllVivientes().then((l) => l.length);
    final servidores = await _dbService.getAllServidores().then(
      (l) => l.length,
    );
    setState(() {
      _pendingCount = pending;
      _totalCount = total;
      _servidoresCount = servidores;
    });
  }

  Future<void> _sendRecords() async {
    setState(() {
      _isLoading = true;
    });

    try {
      List<Viviente> recordsToSend = [];
      bool resendingAll = false;

      // Determine what to send
      if (_pendingCount > 0) {
        recordsToSend = await _dbService.getPendingVivientes();
      } else {
        // If no pending, confirm if user wants to resend all
        if (!mounted) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Reenviar Registros'),
            content: Text(
              'No hay registros pendientes. ¿Desea reenviar todos los $_totalCount registros históricos?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Reenviar Todo'),
              ),
            ],
          ),
        );

        if (confirm == true) {
          recordsToSend = await _dbService.getAllVivientes();
          resendingAll = true;
        } else {
          setState(() => _isLoading = false);
          return;
        }
      }

      if (recordsToSend.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay registros para enviar')),
          );
        }
        return;
      }

      // Generate batch ID
      final loteId = resendingAll
          ? 'REENVIO_${DateTime.now().millisecondsSinceEpoch}'
          : 'LOTE_${DateTime.now().millisecondsSinceEpoch}';

      // Generate CSV
      final csvPath = await _csvService.generateCSV(recordsToSend);

      // Mark as sent (only if not resending, or update if needed)
      if (!resendingAll) {
        final ids = recordsToSend.map((v) => v.id!).toList();
        await _dbService.markAsSent(ids, loteId);
      }

      // Send via email
      await _emailService.sendCSVByEmail(
        csvPath: csvPath,
        recordCount: recordsToSend.length,
        loteId: loteId,
      );

      // Refresh count
      await _loadCounts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${recordsToSend.length} registro(s) preparados para envío',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EJEC'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: SyncService().isSyncingNotifier,
            builder: (context, isSyncing, child) {
              if (isSyncing) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return IconButton(
                icon: Icon(
                  _isOnline ? Icons.cloud_done : Icons.cloud_off,
                  color: _isOnline ? Colors.green : Colors.red,
                ),
                onPressed: _isOnline
                    ? () => SyncService().syncPendingData()
                    : null,
                tooltip: _isOnline
                    ? 'Sincronizar ahora'
                    : 'Sin conexión a internet',
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 150,
                width: 150,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              const Text(
                'Registro',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Encuentro de Jóvenes en Cristo',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 48),
              if (_pendingCount > 0)
                Card(
                  color: Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.pending_actions, color: Colors.orange),
                        const SizedBox(width: 12),
                        Text(
                          '$_pendingCount registro(s) pendiente(s)',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegistrationFormScreen(),
                      ),
                    );
                    _loadCounts();
                  },
                  icon: const Icon(Icons.person_add),
                  label: const Text(
                    'Registro Viviente',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VivientesListScreen(),
                      ),
                    );
                    _loadCounts();
                  },
                  icon: const Icon(Icons.list),
                  label: const Text(
                    'Ver Registros Vivientes',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_totalCount > 0)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _sendRecords,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(_pendingCount > 0 ? Icons.send : Icons.history),
                    label: Text(
                      _isLoading
                          ? 'Enviando...'
                          : (_pendingCount > 0
                                ? 'Enviar Registros'
                                : 'Reenviar Todo'),
                      style: const TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pendingCount > 0
                          ? Colors.green
                          : Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ServidoresListScreen(),
                      ),
                    );
                    _loadCounts();
                  },
                  icon: const Icon(Icons.people),
                  label: Text(
                    'Registro de Servidores',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
