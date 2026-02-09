import 'package:flutter/material.dart';
import 'package:app_ejec/models/viviente.dart';
import 'package:app_ejec/services/database_service.dart';
import 'package:app_ejec/services/csv_service.dart';
import 'package:app_ejec/services/email_service.dart';
import 'package:app_ejec/screens/registration_form_screen.dart';
import 'package:app_ejec/screens/viviente_detail_screen.dart';
import 'package:app_ejec/services/sync_service.dart';
import 'package:app_ejec/services/api_service.dart';
import 'package:app_ejec/services/device_service.dart';

class VivientesListScreen extends StatefulWidget {
  const VivientesListScreen({super.key});

  @override
  State<VivientesListScreen> createState() => _VivientesListScreenState();
}

class _VivientesListScreenState extends State<VivientesListScreen> {
  final _dbService = DatabaseService.instance;
  final _csvService = CsvService();
  final _emailService = EmailService();
  List<Viviente> _vivientes = [];
  List<Viviente> _filteredVivientes = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadVivientes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadVivientes() async {
    setState(() => _isLoading = true);
    try {
      final list = await _dbService.getAllVivientes();
      setState(() {
        _vivientes = list;
        _filterVivientes(_searchController.text);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar lista: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterVivientes(String query) {
    if (query.isEmpty) {
      setState(() => _filteredVivientes = _vivientes);
    } else {
      setState(() {
        _filteredVivientes = _vivientes
            .where(
              (v) => v.apellidosNombres.toLowerCase().contains(
                query.toLowerCase(),
              ),
            )
            .toList();
      });
    }
  }

  Future<void> _deleteViviente(Viviente viviente) async {
    if (viviente.estado == 'ENVIADO') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pueden eliminar registros ya enviados'),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Viviente'),
        content: Text(
          '¿Seguro que desea eliminar a ${viviente.apellidosNombres}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && viviente.id != null) {
      try {
        await _dbService.deleteViviente(viviente.id!);
        _loadVivientes();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Registro eliminado')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
        }
      }
    }
  }

  Future<void> _sendVivienteOnline(Viviente viviente) async {
    setState(() => _isLoading = true);
    try {
      final dispositivoId = await DeviceService.instance.getDeviceId();
      final loteId = 'SYNC_V_INDIV_${DateTime.now().millisecondsSinceEpoch}';

      final success = await ApiService().sendVivientes(
        dispositivoId: dispositivoId,
        loteEnvio: loteId,
        data: [viviente.toMap()],
      );

      if (success && viviente.id != null) {
        await _dbService.markAsSent([viviente.id!], loteId);
        _loadVivientes();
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

  Future<void> _resendViviente(Viviente viviente) async {
    setState(() => _isLoading = true);
    try {
      // Generate unique batch ID for this resend
      final loteId = 'REENVIO_${DateTime.now().millisecondsSinceEpoch}';

      // Generate CSV for single record
      final csvPath = await _csvService.generateCSV([viviente]);

      // Update DB status if not already sent
      if (viviente.id != null) {
        // We always update the LOTE ID to track latest send
        await _dbService.markAsSent([viviente.id!], loteId);
      }

      // Send email
      await _emailService.sendCSVByEmail(
        csvPath: csvPath,
        recordCount: 1,
        loteId: loteId,
      );

      _loadVivientes();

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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al reenviar: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Vivientes'),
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
                  (_) => _loadVivientes(),
                ),
                tooltip: 'Sincronizar ahora',
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVivientes,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filterVivientes,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredVivientes.isEmpty
                ? const Center(child: Text('No hay registros encontrados'))
                : ListView.builder(
                    itemCount: _filteredVivientes.length,
                    itemBuilder: (context, index) {
                      final viviente = _filteredVivientes[index];
                      final isSent = viviente.estado == 'ENVIADO';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSent
                                ? Colors.blue
                                : Colors.green,
                            child: Icon(
                              isSent ? Icons.check : Icons.access_time,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            viviente.apellidosNombres,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(viviente.fechaRegistro),
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isSent
                                      ? Colors.blue[100]
                                      : Colors.green[100],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  viviente.estado,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isSent
                                        ? Colors.blue[900]
                                        : Colors.green[900],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        RegistrationFormScreen(
                                          viviente: viviente,
                                        ),
                                  ),
                                );
                                _loadVivientes();
                              } else if (value == 'delete') {
                                _deleteViviente(viviente);
                              } else if (value == 'resend') {
                                _resendViviente(viviente);
                              } else if (value == 'send_online') {
                                _sendVivienteOnline(viviente);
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
                                value: 'resend',
                                child: Row(
                                  children: [
                                    Icon(Icons.send, color: Colors.green),
                                    SizedBox(width: 8),
                                    Text('Enviar (Archivo/Offline)'),
                                  ],
                                ),
                              ),
                              if (!isSent)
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
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    VivienteDetailScreen(viviente: viviente),
                              ),
                            );
                            _loadVivientes();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RegistrationFormScreen(),
            ),
          );
          _loadVivientes();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
