class Viviente {
  final int? id;
  final String codigoViviente;
  final String apellidos;
  final String nombres;
  final String? dni;
  final int edad;
  final String sexo;
  final String fechaNacimiento;
  final String lugarNacimiento;
  final String vivePapa;
  final String viveMama;
  final String viveOtros;
  final String? profesion;
  final String ocupacion;
  final String direccion;
  final String? urbanizacion;
  final String distrito;
  final String departamento;
  final String? telefonoFijo;
  final String? celular;
  final String? email;
  final String? fechaConversion;
  final String? fechaBautismo;
  final String? estadoEspiritual;
  final String? asisteIacymPc;
  final String? iglesiaAsiste;
  final String? fechaEjec;
  final String? lugarEjec;
  final String? invitadoPor;
  final String? enfermedadMedicacion;
  final String? zonaPucallpa;
  final String? observaciones;
  final String? apoderadoNombre;
  final String? apoderadoCelular;
  final String? apoderadoParentesco;
  final String dispositivoId;
  final String? loteEnvio;
  final String fechaRegistro;
  final String estado; // PENDIENTE_ENVIO, ENVIADO

  // Computado para compatibilidad si es necesario
  String get apellidosNombres => '$apellidos $nombres'.trim();

  Viviente({
    this.id,
    required this.codigoViviente,
    required this.apellidos,
    required this.nombres,
    this.dni,
    required this.edad,
    required this.sexo,
    required this.fechaNacimiento,
    required this.lugarNacimiento,
    required this.vivePapa,
    required this.viveMama,
    required this.viveOtros,
    this.profesion,
    required this.ocupacion,
    required this.direccion,
    this.urbanizacion,
    required this.distrito,
    required this.departamento,
    this.telefonoFijo,
    this.celular,
    this.email,
    this.fechaConversion,
    this.fechaBautismo,
    this.estadoEspiritual,
    this.asisteIacymPc,
    this.iglesiaAsiste,
    this.fechaEjec,
    this.lugarEjec,
    this.invitadoPor,
    this.enfermedadMedicacion,
    this.zonaPucallpa,
    this.observaciones,
    this.apoderadoNombre,
    this.apoderadoCelular,
    this.apoderadoParentesco,
    required this.dispositivoId,
    this.loteEnvio,
    required this.fechaRegistro,
    this.estado = 'PENDIENTE_ENVIO',
  });

  // Convert Viviente to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'codigo_viviente': codigoViviente,
      'apellidos': apellidos,
      'nombres': nombres,
      'dni': dni,
      'apellidos_nombres': apellidosNombres, // Re-added for DB compatibility
      'edad': edad,
      'sexo': sexo,
      'fecha_nacimiento': fechaNacimiento,
      'lugar_nacimiento': lugarNacimiento,
      'vive_papa': vivePapa,
      'vive_mama': viveMama,
      'vive_otros': viveOtros,
      'profesion': profesion,
      'ocupacion': ocupacion,
      'direccion': direccion,
      'urbanizacion': urbanizacion,
      'distrito': distrito,
      'departamento': departamento,
      'telefono_fijo': telefonoFijo,
      'celular': celular,
      'email': email,
      'fecha_conversion': fechaConversion,
      'fecha_bautismo': fechaBautismo,
      'estado_espiritual': estadoEspiritual,
      'asiste_iacym_pc': asisteIacymPc,
      'iglesia_asiste': iglesiaAsiste,
      'fecha_ejec': fechaEjec,
      'lugar_ejec': lugarEjec,
      'invitado_por': invitadoPor,
      'enfermedad_medicacion': enfermedadMedicacion,
      'zona_pucallpa': zonaPucallpa,
      'observaciones': observaciones,
      'apoderado_nombre': apoderadoNombre,
      'apoderado_celular': apoderadoCelular,
      'apoderado_parentesco': apoderadoParentesco,
      'dispositivo_id': dispositivoId,
      'lote_envio': loteEnvio,
      'fecha_registro': fechaRegistro,
      'estado': estado,
    };
  }

  // Create Viviente from Map
  factory Viviente.fromMap(Map<String, dynamic> map) {
    // Manejar migración si nombres es null (DB vieja tenía solo apellidos_nombres)
    return Viviente(
      id: map['id'],
      codigoViviente: map['codigo_viviente'],
      apellidos:
          map['apellidos'] ??
          map['apellidos_nombres'] ??
          '', // Fallback para datos viejos si falta columna
      nombres: map['nombres'] ?? '',
      dni: map['dni'],
      edad: map['edad'],
      sexo: map['sexo'],
      fechaNacimiento: map['fecha_nacimiento'],
      lugarNacimiento: map['lugar_nacimiento'],
      vivePapa: map['vive_papa'],
      viveMama: map['vive_mama'],
      viveOtros: map['vive_otros'],
      profesion: map['profesion'],
      ocupacion: map['ocupacion'],
      direccion: map['direccion'],
      urbanizacion: map['urbanizacion'],
      distrito: map['distrito'],
      departamento: map['departamento'],
      telefonoFijo: map['telefono_fijo'],
      celular: map['celular'],
      email: map['email'],
      fechaConversion: map['fecha_conversion'],
      fechaBautismo: map['fecha_bautismo'],
      estadoEspiritual: map['estado_espiritual'],
      asisteIacymPc: map['asiste_iacym_pc'],
      iglesiaAsiste: map['iglesia_asiste'],
      fechaEjec: map['fecha_ejec'],
      lugarEjec: map['lugar_ejec'],
      invitadoPor: map['invitado_por'],
      enfermedadMedicacion: map['enfermedad_medicacion'],
      zonaPucallpa: map['zona_pucallpa'],
      observaciones: map['observaciones'],
      apoderadoNombre: map['apoderado_nombre'],
      apoderadoCelular: map['apoderado_celular'],
      apoderadoParentesco: map['apoderado_parentesco'],
      dispositivoId: map['dispositivo_id'],
      loteEnvio: map['lote_envio'],
      fechaRegistro: map['fecha_registro'],
      estado: map['estado'] ?? 'PENDIENTE_ENVIO',
    );
  }

  // Create a copy with modified fields
  Viviente copyWith({
    int? id,
    String? codigoViviente,
    String? apellidos,
    String? nombres,
    String? dni,
    int? edad,
    String? sexo,
    String? fechaNacimiento,
    String? lugarNacimiento,
    String? vivePapa,
    String? viveMama,
    String? viveOtros,
    String? profesion,
    String? ocupacion,
    String? direccion,
    String? urbanizacion,
    String? distrito,
    String? departamento,
    String? telefonoFijo,
    String? celular,
    String? email,
    String? fechaConversion,
    String? fechaBautismo,
    String? estadoEspiritual,
    String? asisteIacymPc,
    String? iglesiaAsiste,
    String? fechaEjec,
    String? lugarEjec,
    String? invitadoPor,
    String? enfermedadMedicacion,
    String? zonaPucallpa,
    String? observaciones,
    String? apoderadoNombre,
    String? apoderadoCelular,
    String? apoderadoParentesco,
    String? dispositivoId,
    String? loteEnvio,
    String? fechaRegistro,
    String? estado,
  }) {
    return Viviente(
      id: id ?? this.id,
      codigoViviente: codigoViviente ?? this.codigoViviente,
      apellidos: apellidos ?? this.apellidos,
      nombres: nombres ?? this.nombres,
      dni: dni ?? this.dni,
      edad: edad ?? this.edad,
      sexo: sexo ?? this.sexo,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      lugarNacimiento: lugarNacimiento ?? this.lugarNacimiento,
      vivePapa: vivePapa ?? this.vivePapa,
      viveMama: viveMama ?? this.viveMama,
      viveOtros: viveOtros ?? this.viveOtros,
      profesion: profesion ?? this.profesion,
      ocupacion: ocupacion ?? this.ocupacion,
      direccion: direccion ?? this.direccion,
      urbanizacion: urbanizacion ?? this.urbanizacion,
      distrito: distrito ?? this.distrito,
      departamento: departamento ?? this.departamento,
      telefonoFijo: telefonoFijo ?? this.telefonoFijo,
      celular: celular ?? this.celular,
      email: email ?? this.email,
      fechaConversion: fechaConversion ?? this.fechaConversion,
      fechaBautismo: fechaBautismo ?? this.fechaBautismo,
      estadoEspiritual: estadoEspiritual ?? this.estadoEspiritual,
      asisteIacymPc: asisteIacymPc ?? this.asisteIacymPc,
      iglesiaAsiste: iglesiaAsiste ?? this.iglesiaAsiste,
      fechaEjec: fechaEjec ?? this.fechaEjec,
      lugarEjec: lugarEjec ?? this.lugarEjec,
      invitadoPor: invitadoPor ?? this.invitadoPor,
      enfermedadMedicacion: enfermedadMedicacion ?? this.enfermedadMedicacion,
      zonaPucallpa: zonaPucallpa ?? this.zonaPucallpa,
      observaciones: observaciones ?? this.observaciones,
      apoderadoNombre: apoderadoNombre ?? this.apoderadoNombre,
      apoderadoCelular: apoderadoCelular ?? this.apoderadoCelular,
      apoderadoParentesco: apoderadoParentesco ?? this.apoderadoParentesco,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      loteEnvio: loteEnvio ?? this.loteEnvio,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      estado: estado ?? this.estado,
    );
  }
}
