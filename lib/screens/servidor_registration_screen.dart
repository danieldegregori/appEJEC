import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:app_ejec/models/servidor.dart';
import 'package:app_ejec/services/database_service.dart';
import 'package:app_ejec/widgets/custom_text_field.dart';
import 'package:app_ejec/widgets/custom_date_picker.dart';

class ServidorRegistrationFormScreen extends StatefulWidget {
  final Servidor? servidor;
  const ServidorRegistrationFormScreen({super.key, this.servidor});

  @override
  State<ServidorRegistrationFormScreen> createState() =>
      _ServidorRegistrationFormScreenState();
}

class _ServidorRegistrationFormScreenState
    extends State<ServidorRegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService.instance;
  bool _isLoading = false;

  // Controllers
  late final TextEditingController _dniController;
  late final TextEditingController _nombresController;
  late final TextEditingController _apellidosController;
  late final TextEditingController _ministerioController;
  late final TextEditingController _direccionController;
  late final TextEditingController _emailController;
  late final TextEditingController _celularController;
  late final TextEditingController _ejecYearController;
  late final TextEditingController _iglesiaAsisteController;

  DateTime? _fechaNacimiento;
  String? _asisteIacym;
  int _edad = 0;

  @override
  void initState() {
    super.initState();
    final s = widget.servidor;
    _dniController = TextEditingController(text: s?.dni);
    _nombresController = TextEditingController(text: s?.nombres);
    _apellidosController = TextEditingController(text: s?.apellidos);
    _ministerioController = TextEditingController(text: s?.ministerio);
    _direccionController = TextEditingController(text: s?.direccion);
    _emailController = TextEditingController(text: s?.email);
    _celularController = TextEditingController(text: s?.celular);
    _ejecYearController = TextEditingController(text: s?.fechaEjecVivio);
    _iglesiaAsisteController = TextEditingController(text: s?.iglesiaAsiste);

    if (s != null) {
      _edad = s.edad;
      _asisteIacym = s.asisteIacymPc;
      try {
        if (s.fechaNacimiento.isNotEmpty) {
          _fechaNacimiento = DateFormat('dd-MM-yyyy').parse(s.fechaNacimiento);
        }
      } catch (e) {
        debugPrint('Error parsing birth date: $e');
      }
    }
  }

  @override
  void dispose() {
    _dniController.dispose();
    _nombresController.dispose();
    _apellidosController.dispose();
    _ministerioController.dispose();
    _direccionController.dispose();
    _emailController.dispose();
    _celularController.dispose();
    _ejecYearController.dispose();
    _iglesiaAsisteController.dispose();
    super.dispose();
  }

  void _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    setState(() {
      _edad = age;
    });
  }

  bool get _shouldDisableIglesiaAsiste {
    return _asisteIacym == 'Sí';
  }

  Future<void> _saveServidor() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor complete los campos obligatorios'),
        ),
      );
      return;
    }

    if (_fechaNacimiento == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La fecha de nacimiento es obligatoria')),
      );
      return;
    }

    if (_ejecYearController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El año que vivió su EJEC es obligatorio'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final servidor = Servidor(
        id: widget.servidor?.id,
        dni: _dniController.text.trim(),
        nombres: _nombresController.text.trim(),
        apellidos: _apellidosController.text.trim(),
        fechaNacimiento: DateFormat('dd-MM-yyyy').format(_fechaNacimiento!),
        edad: _edad,
        fechaEjecVivio: _ejecYearController.text.trim(),
        ministerio: _ministerioController.text.trim(),
        direccion: _direccionController.text.trim(),
        email: _emailController.text.trim(),
        celular: _celularController.text.trim(),
        fechaRegistro:
            widget.servidor?.fechaRegistro ??
            DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now()),
        estado: widget.servidor?.estado ?? 'PENDIENTE_ENVIO',
        asisteIacymPc: _asisteIacym,
        iglesiaAsiste: _shouldDisableIglesiaAsiste
            ? 'IACYM PC'
            : _iglesiaAsisteController.text.trim(),
      );

      if (widget.servidor != null) {
        await _dbService.updateServidor(servidor.toMap());
      } else {
        await _dbService.insertServidor(servidor.toMap());
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.servidor != null
                  ? 'Servidor actualizado exitosamente'
                  : 'Servidor registrado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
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
        title: Text(
          widget.servidor != null ? 'Editar Servidor' : 'Nuevo Servidor',
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionTitle('Datos Personales'),
                    CustomTextField(
                      label: 'DNI',
                      controller: _dniController,
                      required: true,
                      keyboardType: TextInputType.number,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Nombres',
                            controller: _nombresController,
                            required: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Apellidos',
                            controller: _apellidosController,
                            required: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomDatePicker(
                            label: 'Fecha de Nacimiento',
                            selectedDate: _fechaNacimiento,
                            onDateSelected: (date) {
                              setState(() {
                                _fechaNacimiento = date;
                              });
                              _calculateAge(date);
                            },
                            required: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            key: ValueKey(_edad),
                            initialValue: _edad.toString(),
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: 'Edad',
                              border: OutlineInputBorder(),
                              filled: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle('Datos EJEC'),
                    CustomTextField(
                      label: 'Año en que vivió su EJEC',
                      controller: _ejecYearController,
                      required: true,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Ministerio en que se encuentra',
                      controller: _ministerioController,
                      required: true,
                    ),
                    CustomTextField(
                      label: 'Dirección',
                      controller: _direccionController,
                      required: true,
                    ),
                    CustomTextField(
                      label: 'Correo Electrónico',
                      controller: _emailController,
                      required: true,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    CustomTextField(
                      label: 'Celular',
                      controller: _celularController,
                      required: true,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildSectionTitle('Datos Eclesiásticos'),
                    Row(
                      children: [
                        const Text(
                          'Asiste a la IACYM de P.C.:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Radio<String>(
                          value: 'Sí',
                          groupValue: _asisteIacym,
                          onChanged: (val) => setState(() {
                            _asisteIacym = val;
                            if (_shouldDisableIglesiaAsiste) {
                              _iglesiaAsisteController.text = 'IACYM PC';
                            } else {
                              _iglesiaAsisteController.clear();
                            }
                          }),
                        ),
                        const Text('SI'),
                        Radio<String>(
                          value: 'No',
                          groupValue: _asisteIacym,
                          onChanged: (val) =>
                              setState(() => _asisteIacym = val),
                        ),
                        const Text('NO'),
                      ],
                    ),
                    IgnorePointer(
                      ignoring: _shouldDisableIglesiaAsiste,
                      child: Opacity(
                        opacity: _shouldDisableIglesiaAsiste ? 0.5 : 1.0,
                        child: CustomTextField(
                          label: 'Igl. que asiste',
                          controller: _iglesiaAsisteController,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveServidor,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        widget.servidor != null
                            ? 'ACTUALIZAR SERVIDOR'
                            : 'GUARDAR SERVIDOR',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const Divider(thickness: 1.5),
        ],
      ),
    );
  }
}
