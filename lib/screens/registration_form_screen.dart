import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:app_ejec/models/viviente.dart';
import 'package:app_ejec/services/database_service.dart';
import 'package:app_ejec/services/device_service.dart';
import 'package:app_ejec/widgets/custom_text_field.dart';
import 'package:app_ejec/widgets/custom_dropdown.dart';
import 'package:app_ejec/widgets/custom_date_picker.dart';

class RegistrationFormScreen extends StatefulWidget {
  final Viviente? viviente;
  const RegistrationFormScreen({super.key, this.viviente});

  @override
  State<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService.instance;
  bool _isLoading = false;

  // Controllers
  late final TextEditingController _apellidosController;
  late final TextEditingController _nombresController;
  late final TextEditingController _dniController;
  late final TextEditingController _lugarNacimientoController;
  late final TextEditingController _viveOtrosController;
  late final TextEditingController _profesionController;
  late final TextEditingController _ocupacionController;
  late final TextEditingController _direccionController;
  late final TextEditingController _urbanizacionController;
  late final TextEditingController _distritoController;
  late final TextEditingController _departamentoController;
  late final TextEditingController _telefonoFijoController;
  late final TextEditingController _celularController;
  late final TextEditingController _emailController;
  late final TextEditingController _iglesiaAsisteController;
  late final TextEditingController _invitadoPorController;
  late final TextEditingController _enfermedadController;
  late final TextEditingController _zonaPucallpaController;
  late final TextEditingController _observacionesController;
  late final TextEditingController _apoderadoNombreController;
  late final TextEditingController _apoderadoCelularController;
  late final TextEditingController _apoderadoParentescoController;

  DateTime? _fechaNacimiento;
  DateTime? _fechaConversion;
  DateTime? _fechaBautismo;

  String? _sexo;
  String? _vivePapa;
  String? _viveMama;
  String? _estadoEspiritual;
  String? _asisteIacym;

  int _edad = 0;

  @override
  void initState() {
    super.initState();
    final v = widget.viviente;
    _apellidosController = TextEditingController(text: v?.apellidos);
    _nombresController = TextEditingController(text: v?.nombres);
    _dniController = TextEditingController(text: v?.dni);
    _lugarNacimientoController = TextEditingController(
      text: v?.lugarNacimiento,
    );
    _viveOtrosController = TextEditingController(text: v?.viveOtros);
    _profesionController = TextEditingController(text: v?.profesion);
    _ocupacionController = TextEditingController(text: v?.ocupacion);
    _direccionController = TextEditingController(text: v?.direccion);
    _urbanizacionController = TextEditingController(text: v?.urbanizacion);
    _distritoController = TextEditingController(text: v?.distrito);
    _departamentoController = TextEditingController(text: v?.departamento);
    _telefonoFijoController = TextEditingController(text: v?.telefonoFijo);
    _celularController = TextEditingController(text: v?.celular);
    _emailController = TextEditingController(text: v?.email);
    _iglesiaAsisteController = TextEditingController(text: v?.iglesiaAsiste);
    _invitadoPorController = TextEditingController(text: v?.invitadoPor);
    _enfermedadController = TextEditingController(
      text: v?.enfermedadMedicacion,
    );
    _zonaPucallpaController = TextEditingController(text: v?.zonaPucallpa);
    _observacionesController = TextEditingController(text: v?.observaciones);
    _apoderadoNombreController = TextEditingController(
      text: v?.apoderadoNombre,
    );
    _apoderadoCelularController = TextEditingController(
      text: v?.apoderadoCelular,
    );
    _apoderadoParentescoController = TextEditingController(
      text: v?.apoderadoParentesco,
    );

    if (v != null) {
      _edad = v.edad;
      // Map old 'M'/'F' to new UI values if necessary, or just use existing
      _sexo = v.sexo == 'M' || v.sexo == 'Masculino'
          ? 'Masculino'
          : (v.sexo == 'F' || v.sexo == 'Femenino' ? 'Femenino' : v.sexo);
      _vivePapa = v.vivePapa;
      _viveMama = v.viveMama;
      _estadoEspiritual = v.estadoEspiritual;
      _asisteIacym = v.asisteIacymPc;

      try {
        if (v.fechaNacimiento.isNotEmpty) {
          _fechaNacimiento = DateFormat('dd-MM-yyyy').parse(v.fechaNacimiento);
        }
        if (v.fechaConversion != null && v.fechaConversion!.isNotEmpty) {
          _fechaConversion = DateFormat('dd-MM-yyyy').parse(v.fechaConversion!);
        }
        if (v.fechaBautismo != null && v.fechaBautismo!.isNotEmpty) {
          _fechaBautismo = DateFormat('dd-MM-yyyy').parse(v.fechaBautismo!);
        }
      } catch (e) {
        debugPrint('Error parsing dates: $e');
      }
    }
  }

  @override
  void dispose() {
    _apellidosController.dispose();
    _nombresController.dispose();
    _dniController.dispose();
    _lugarNacimientoController.dispose();
    _viveOtrosController.dispose();
    _profesionController.dispose();
    _ocupacionController.dispose();
    _direccionController.dispose();
    _urbanizacionController.dispose();
    _distritoController.dispose();
    _departamentoController.dispose();
    _telefonoFijoController.dispose();
    _celularController.dispose();
    _emailController.dispose();
    _iglesiaAsisteController.dispose();
    _invitadoPorController.dispose();
    _enfermedadController.dispose();
    _zonaPucallpaController.dispose();
    _observacionesController.dispose();
    _apoderadoNombreController.dispose();
    _apoderadoCelularController.dispose();
    _apoderadoParentescoController.dispose();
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

  // Logic helpers
  bool get _shouldDisableViveOtros {
    return _vivePapa == 'Sí' || _viveMama == 'Sí';
  }

  bool get _shouldDisableIglesiaAsiste {
    return _asisteIacym == 'Sí';
  }

  bool get _shouldDisableEclesiasticalDates {
    return _estadoEspiritual == 'Inconverso';
  }

  Future<void> _saveViviente() async {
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

    setState(() {
      _isLoading = true;
    });

    try {
      // Check duplicate only if necessary
      bool shouldCheckDuplicate = true;
      if (widget.viviente != null) {
        final sameName =
            widget.viviente!.apellidos == _apellidosController.text.trim() &&
            widget.viviente!.nombres == _nombresController.text.trim();
        final sameBirth =
            widget.viviente!.fechaNacimiento ==
            DateFormat('dd-MM-yyyy').format(_fechaNacimiento!);
        if (sameName && sameBirth) {
          shouldCheckDuplicate = false;
        }
      }

      if (shouldCheckDuplicate) {
        final isDuplicate = await _dbService.checkDuplicate(
          _apellidosController.text.trim(),
          _nombresController.text.trim(),
          DateFormat('dd-MM-yyyy').format(_fechaNacimiento!),
        );

        if (isDuplicate && mounted) {
          // ... duplicate logic ...
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Ya existe un viviente con este nombre y fecha de nacimiento',
              ),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      String codigoViviente;
      String deviceId;
      String fechaRegistro;
      int? id;
      String loteEnvio;
      String estado;

      if (widget.viviente != null) {
        codigoViviente = widget.viviente!.codigoViviente;
        deviceId = widget.viviente!.dispositivoId;
        fechaRegistro = widget.viviente!.fechaRegistro;
        id = widget.viviente!.id;
        loteEnvio = widget.viviente!.loteEnvio ?? '';
        estado = widget.viviente!.estado;
      } else {
        deviceId = await DeviceService.instance.getDeviceId();
        const uuid = Uuid();
        codigoViviente = uuid.v4().substring(0, 8).toUpperCase();
        fechaRegistro = DateFormat(
          'dd-MM-yyyy HH:mm:ss',
        ).format(DateTime.now());
        loteEnvio = '';
        estado = 'PENDIENTE_ENVIO';
      }

      // Conditional Logic: Clear fields if disabled
      final finalViveOtros = _shouldDisableViveOtros
          ? ''
          : _viveOtrosController.text.trim();
      final finalIglesiaAsiste = _shouldDisableIglesiaAsiste
          ? 'IACYM PC'
          : _iglesiaAsisteController.text.trim();

      // Conditional Logic for dates
      final finalFechaConversion = _shouldDisableEclesiasticalDates
          ? null
          : (_fechaConversion != null
                ? DateFormat('dd-MM-yyyy').format(_fechaConversion!)
                : null);
      final finalFechaBautismo = _shouldDisableEclesiasticalDates
          ? null
          : (_fechaBautismo != null
                ? DateFormat('dd-MM-yyyy').format(_fechaBautismo!)
                : null);

      final viviente = Viviente(
        id: id,
        codigoViviente: codigoViviente,
        apellidos: _apellidosController.text.trim(),
        nombres: _nombresController.text.trim(),
        dni: _dniController.text.trim(),
        edad: _edad,
        sexo: _sexo ?? 'Masculino',
        fechaNacimiento: DateFormat('dd-MM-yyyy').format(_fechaNacimiento!),
        lugarNacimiento: _lugarNacimientoController.text.trim(),
        vivePapa: _vivePapa ?? 'No',
        viveMama: _viveMama ?? 'No',
        viveOtros: finalViveOtros,
        profesion: _profesionController.text.trim(),
        ocupacion: _ocupacionController.text.trim(),
        direccion: _direccionController.text.trim(),
        urbanizacion: _urbanizacionController.text.trim(),
        distrito: _distritoController.text.trim(),
        departamento: _departamentoController.text.trim(),
        telefonoFijo: _telefonoFijoController.text.trim(),
        celular: _celularController.text.trim(),
        email: _emailController.text.trim(),
        fechaConversion: finalFechaConversion,
        fechaBautismo: finalFechaBautismo,
        estadoEspiritual: _estadoEspiritual,
        asisteIacymPc: _asisteIacym,
        iglesiaAsiste: finalIglesiaAsiste,
        fechaEjec: null, // Removed
        lugarEjec: null, // Removed
        invitadoPor: _invitadoPorController.text.trim(),
        enfermedadMedicacion: _enfermedadController.text.trim(),
        zonaPucallpa: _zonaPucallpaController.text.trim(),
        observaciones: _observacionesController.text.trim(),
        apoderadoNombre: _apoderadoNombreController.text.trim(),
        apoderadoCelular: _apoderadoCelularController.text.trim(),
        apoderadoParentesco: _apoderadoParentescoController.text.trim(),
        dispositivoId: deviceId,
        fechaRegistro: fechaRegistro,
        estado: estado,
        loteEnvio: loteEnvio,
      );

      if (widget.viviente != null) {
        await _dbService.updateViviente(viviente);
      } else {
        await _dbService.insertViviente(viviente);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.viviente != null
                  ? 'Viviente actualizado exitosamente'
                  : 'Viviente registrado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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
          widget.viviente != null ? 'Editar Viviente' : 'Nuevo Viviente',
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
                    CustomTextField(
                      label: 'DNI',
                      controller: _dniController,
                      keyboardType: TextInputType.number,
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
                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown(
                            label: 'Sexo',
                            value: _sexo,
                            items: const ['Masculino', 'Femenino'],
                            onChanged: (val) => setState(() => _sexo = val),
                            required: true,
                          ),
                        ),
                      ],
                    ),
                    CustomTextField(
                      label: 'Lugar de Nacimiento',
                      controller: _lugarNacimientoController,
                      required: true,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown(
                            label: 'Vive con Papá',
                            value: _vivePapa,
                            items: const ['Sí', 'No'],
                            onChanged: (val) {
                              setState(() {
                                _vivePapa = val;
                                if (_shouldDisableViveOtros) {
                                  _viveOtrosController.clear();
                                }
                              });
                            },
                            required: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomDropdown(
                            label: 'Vive con Mamá',
                            value: _viveMama,
                            items: const ['Sí', 'No'],
                            onChanged: (val) {
                              setState(() {
                                _viveMama = val;
                                if (_shouldDisableViveOtros) {
                                  _viveOtrosController.clear();
                                }
                              });
                            },
                            required: true,
                          ),
                        ),
                      ],
                    ),
                    IgnorePointer(
                      ignoring: _shouldDisableViveOtros,
                      child: Opacity(
                        opacity: _shouldDisableViveOtros ? 0.5 : 1.0,
                        child: CustomTextField(
                          label: 'Vive con Otros (Especificar)',
                          controller: _viveOtrosController,
                          // require validation logic: only if enabled
                          required: !_shouldDisableViveOtros,
                        ),
                      ),
                    ),
                    CustomTextField(
                      label: 'Profesión',
                      controller: _profesionController,
                    ),
                    CustomTextField(
                      label: 'Ocupación',
                      controller: _ocupacionController,
                      required: true,
                    ),

                    const SizedBox(height: 16),
                    _buildSectionTitle('Datos de Contacto'),
                    CustomTextField(
                      label: 'Dirección Actual',
                      controller: _direccionController,
                      required: true,
                    ),
                    CustomTextField(
                      label: 'Urb./ Coopert. / AAHH',
                      controller: _urbanizacionController,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Distrito',
                            controller: _distritoController,
                            required: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Dpto.',
                            controller: _departamentoController,
                            required: true,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Fijo',
                            controller: _telefonoFijoController,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Celular',
                            controller: _celularController,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                      ],
                    ),
                    CustomTextField(
                      label: 'E-mail',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 16),
                    _buildSectionTitle('Datos de Contacto de Apoderado'),
                    CustomTextField(
                      label: 'Nombre y Apellido del Apoderado',
                      controller: _apoderadoNombreController,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Celular Apoderado',
                            controller: _apoderadoCelularController,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            label: 'Parentesco',
                            controller: _apoderadoParentescoController,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    _buildSectionTitle('Datos Eclesiásticos'),
                    Row(
                      children: [
                        const Text(
                          'Estado:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Row(
                            children: [
                              Radio<String>(
                                value: 'Creyente',
                                groupValue: _estadoEspiritual,
                                onChanged: (val) =>
                                    setState(() => _estadoEspiritual = val),
                              ),
                              const Text('Creyente'),
                              const SizedBox(width: 8),
                              Radio<String>(
                                value: 'Inconverso',
                                groupValue: _estadoEspiritual,
                                onChanged: (val) => setState(() {
                                  _estadoEspiritual = val;
                                  if (_shouldDisableEclesiasticalDates) {
                                    _fechaConversion = null;
                                    _fechaBautismo = null;
                                  }
                                }),
                              ),
                              const Text('Inconv.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    IgnorePointer(
                      ignoring: _shouldDisableEclesiasticalDates,
                      child: Opacity(
                        opacity: _shouldDisableEclesiasticalDates ? 0.5 : 1.0,
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDatePicker(
                                label: 'Fecha Conversión',
                                selectedDate: _fechaConversion,
                                onDateSelected: (date) =>
                                    setState(() => _fechaConversion = date),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: CustomDatePicker(
                                label: 'Fecha Bautismo',
                                selectedDate: _fechaBautismo,
                                onDateSelected: (date) =>
                                    setState(() => _fechaBautismo = date),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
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

                    const SizedBox(height: 16),
                    _buildSectionTitle(
                      'Datos de CONTROL (Para ser llenado por el equipo EJEC)',
                    ),
                    CustomTextField(
                      label: 'Invitado por',
                      controller: _invitadoPorController,
                    ),
                    CustomTextField(
                      label:
                          'Sufre alguna enfermedad, o que medicina esta tomando',
                      controller: _enfermedadController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Si vive en la Ciudad de Pucallpa:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Radio<String>(
                            value: 'Callería',
                            groupValue: _zonaPucallpaController.text,
                            onChanged: (val) => setState(
                              () => _zonaPucallpaController.text = val!,
                            ),
                          ),
                          const Text('Callería'),
                          Radio<String>(
                            value: 'Yarinacocha',
                            groupValue: _zonaPucallpaController.text,
                            onChanged: (val) => setState(
                              () => _zonaPucallpaController.text = val!,
                            ),
                          ),
                          const Text('Yarinacocha'),
                          Radio<String>(
                            value: 'Manantay',
                            groupValue: _zonaPucallpaController.text,
                            onChanged: (val) => setState(
                              () => _zonaPucallpaController.text = val!,
                            ),
                          ),
                          const Text('Manantay'),
                        ],
                      ),
                    ),
                    // Hidden field to keep controller consistent if needed, but we use the controller text directly above
                    // CustomTextField(
                    //   label: 'Zona Pucallpa',
                    //   controller: _zonaPucallpaController,
                    // ),
                    CustomTextField(
                      label: 'Observaciones',
                      controller: _observacionesController,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveViviente,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        widget.viviente != null
                            ? 'ACTUALIZAR VIVIENTE'
                            : 'GUARDAR VIVIENTE',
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
