import 'package:flutter/material.dart';
import 'package:app_ejec/models/servidor.dart';
import 'package:app_ejec/services/database_service.dart';
import 'package:app_ejec/services/csv_service.dart';
import 'package:app_ejec/services/email_service.dart';
import 'package:app_ejec/screens/servidor_registration_screen.dart';
import 'package:app_ejec/services/sync_service.dart';
import 'package:app_ejec/services/api_service.dart';
import 'package:app_ejec/services/device_service.dart';

class ServidoresListScreen extends StatefulWidget {
  const ServidoresListScreen({super.key});

  @override
  State<ServidoresListScreen> createState() => _ServidoresListScreenState();
}

class _ServidoresListScreenState extends State<ServidoresListScreen> {
  final _dbService = DatabaseService.instance;
  final _csvService = CsvService();
  final _emailService = EmailService();
  List<Servidor> _servidores = [];
  bool _isLoading = true;
  bool _isExporting = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadServidores();
  }

  Future<void> _loadServidores() async {
    setState(() => _isLoading = true);
    try {
      final maps = await _dbService.getAllServidores();
      setState(() {
        _servidores = maps.map((m) => Servidor.fromMap(m)).toList();
      });
    } catch (e) {
      debugPrint('Error loading servidores: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteServidor(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar este servidor?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbService.deleteServidor(id);
      _loadServidores();
    }
  }

  Future<void> _sendServidor(Servidor s) async {
    setState(() => _isLoading = true);
    try {
      final loteId = 'INDIV_${DateTime.now().millisecondsSinceEpoch}';
      final csvPath = await _csvService.generateServidoresCSV([s.toMap()]);

      await _emailService.sendCSVByEmail(
        csvPath: csvPath,
        recordCount: 1,
        loteId: loteId,
        type: 'Servidores',
      );

      // Update status if needed (we don't have a markAsSent for single server yet,
      // but let's at least update locally if we want to track it)
      await _dbService.markServidoresAsSent([s.id!], loteId);

      _loadServidores();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Archivo preparado para envío'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al enviar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendServidorOnline(Servidor s) async {
    setState(() => _isLoading = true);
    try {
      final dispositivoId = await DeviceService.instance.getDeviceId();
      final loteId = 'SYNC_S_INDIV_${DateTime.now().millisecondsSinceEpoch}';

      final success = await ApiService().sendServidores(
        dispositivoId: dispositivoId,
        loteEnvio: loteId,
        data: [s.toMap()],
      );

      if (success && s.id != null) {
        await _dbService.markServidoresAsSent([s.id!], loteId);
        _loadServidores();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sincronizado online exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Error al sincronizar online. Verifique su conexión.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportServidores() async {
    if (_servidores.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay servidores para exportar')),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final maps = await _dbService.getAllServidores();
      final csvPath = await _csvService.generateServidoresCSV(maps);

      await _emailService.sendCSVByEmail(
        csvPath: csvPath,
        recordCount: maps.length,
        loteId: 'SERVIDORES_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exportación de servidores preparada'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredServidores = _servidores.where((s) {
      final query = _searchController.text.toLowerCase();
      return s.nombres.toLowerCase().contains(query) ||
          s.apellidos.toLowerCase().contains(query) ||
          s.dni.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Servidores'),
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
                icon: const Icon(Icons.sync),
                onPressed: () => SyncService().syncPendingData().then(
                  (_) => _loadServidores(),
                ),
                tooltip: 'Sincronizar ahora',
              );
            },
          ),
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _exportServidores,
              tooltip: 'Exportar Servidores',
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre o DNI',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredServidores.isEmpty
                ? const Center(child: Text('No hay servidores registrados'))
                : ListView.builder(
                    itemCount: filteredServidores.length,
                    itemBuilder: (context, index) {
                      final s = filteredServidores[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          title: Text('${s.apellidos}, ${s.nombres}'),
                          subtitle: Text(
                            'DNI: ${s.dni} | Ministerio: ${s.ministerio}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ServidorRegistrationFormScreen(
                                          servidor: s,
                                        ),
                                  ),
                                );
                                if (result == true) _loadServidores();
                              } else if (value == 'send_offline') {
                                _sendServidor(s);
                              } else if (value == 'send_online') {
                                _sendServidorOnline(s);
                              } else if (value == 'delete') {
                                _deleteServidor(s.id!);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('Editar'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'send_online',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.cloud_upload,
                                      color: Colors.deepPurple,
                                    ),
                                    SizedBox(width: 8),
                                    Text('Enviar Online'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'send_offline',
                                child: Row(
                                  children: [
                                    Icon(Icons.send, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text('Enviar (Archivo/Offline)'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text(
                                      'Eliminar',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ServidorRegistrationFormScreen(),
            ),
          );
          if (result == true) _loadServidores();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
