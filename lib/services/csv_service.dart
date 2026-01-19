import 'dart:io';
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/viviente.dart';

class CsvService {
  Future<String> generateCSV(List<Viviente> vivientes) async {
    if (vivientes.isEmpty) {
      throw Exception('No hay vivientes para exportar');
    }

    List<List<dynamic>> rows = [];

    rows.add([
      'codigo_viviente',
      'apellidos',
      'nombres',
      'dni',
      'edad',
      'sexo',
      'fecha_nacimiento',
      'lugar_nacimiento',
      'vive_papa',
      'vive_mama',
      'vive_otros',
      'profesion',
      'ocupacion',
      'direccion',
      'urbanizacion',
      'distrito',
      'departamento',
      'telefono_fijo',
      'celular',
      'email',
      'fecha_conversion',
      'fecha_bautismo',
      'estado_espiritual',
      'asiste_iacym_pc',
      'iglesia_asiste',
      'invitado_por',
      'enfermedad_medicacion',
      'zona_pucallpa',
      'observaciones',
      'apoderado_nombre',
      'apoderado_celular',
      'apoderado_parentesco',
      'dispositivo_id',
      'lote_envio',
      'fecha_registro',
      'estado',
    ]);

    for (var viviente in vivientes) {
      rows.add([
        viviente.codigoViviente,
        viviente.apellidos,
        viviente.nombres,
        viviente.dni ?? '',
        viviente.edad,
        viviente.sexo,
        viviente.fechaNacimiento,
        viviente.lugarNacimiento,
        viviente.vivePapa,
        viviente.viveMama,
        viviente.viveOtros,
        viviente.profesion ?? '',
        viviente.ocupacion,
        viviente.direccion,
        viviente.urbanizacion ?? '',
        viviente.distrito,
        viviente.departamento,
        viviente.telefonoFijo ?? '',
        viviente.celular ?? '',
        viviente.email ?? '',
        viviente.fechaConversion ?? '',
        viviente.fechaBautismo ?? '',
        viviente.estadoEspiritual ?? '',
        viviente.asisteIacymPc ?? '',
        viviente.iglesiaAsiste ?? '',
        viviente.invitadoPor ?? '',
        viviente.enfermedadMedicacion ?? '',
        viviente.zonaPucallpa ?? '',
        viviente.observaciones ?? '',
        viviente.apoderadoNombre ?? '',
        viviente.apoderadoCelular ?? '',
        viviente.apoderadoParentesco ?? '',
        viviente.dispositivoId,
        viviente.loteEnvio ?? '',
        viviente.fechaRegistro,
        viviente.estado,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    final bom = '\uFEFF';
    final csvWithBom = bom + csv;

    final directory = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    // Remove .csv extension as requested
    final fileName = 'ejec_vivientes_$timestamp';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    await file.writeAsString(csvWithBom, encoding: utf8);

    return filePath;
  }

  Future<String> generateServidoresCSV(
    List<Map<String, dynamic>> servidores,
  ) async {
    List<List<dynamic>> rows = [];

    rows.add([
      'dni',
      'nombres',
      'apellidos',
      'fecha_nacimiento',
      'edad',
      'anio_ejec_vivio',
      'ministerio',
      'direccion',
      'email',
      'celular',
      'fecha_registro',
    ]);

    for (var s in servidores) {
      rows.add([
        s['dni'],
        s['nombres'],
        s['apellidos'],
        s['fecha_nacimiento'],
        s['edad'],
        s['fecha_ejec_vivio'],
        s['ministerio'],
        s['direccion'],
        s['email'],
        s['celular'],
        s['fecha_registro'],
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    final bom = '\uFEFF';
    final csvWithBom = bom + csv;

    final directory = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'ejec_servidores_$timestamp';
    final filePath = '${directory.path}/$fileName';

    final file = File(filePath);
    await file.writeAsString(csvWithBom, encoding: utf8);

    return filePath;
  }

  Future<void> deleteCSV(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      //Ignora errores al eliminar archivos temporales
    }
  }
}
