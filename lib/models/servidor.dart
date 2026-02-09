class Servidor {
  final int? id;
  final String dni;
  final String nombres;
  final String apellidos;
  final String fechaNacimiento;
  final int edad;
  final String fechaEjecVivio;
  final String ministerio;
  final String direccion;
  final String email;
  final String celular;
  final String fechaRegistro;
  final String estado;
  final String? loteEnvio;
  final String? asisteIacymPc;
  final String? iglesiaAsiste;

  Servidor({
    this.id,
    required this.dni,
    required this.nombres,
    required this.apellidos,
    required this.fechaNacimiento,
    required this.edad,
    required this.fechaEjecVivio,
    required this.ministerio,
    required this.direccion,
    required this.email,
    required this.celular,
    required this.fechaRegistro,
    this.estado = 'PENDIENTE_ENVIO',
    this.loteEnvio,
    this.asisteIacymPc,
    this.iglesiaAsiste,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dni': dni,
      'nombres': nombres,
      'apellidos': apellidos,
      'fecha_nacimiento': fechaNacimiento,
      'edad': edad,
      'fecha_ejec_vivio': fechaEjecVivio,
      'ministerio': ministerio,
      'direccion': direccion,
      'email': email,
      'celular': celular,
      'fecha_registro': fechaRegistro,
      'estado': estado,
      'lote_envio': loteEnvio,
      'asiste_iacym_pc': asisteIacymPc,
      'iglesia_asiste': iglesiaAsiste,
    };
  }

  factory Servidor.fromMap(Map<String, dynamic> map) {
    return Servidor(
      id: map['id'],
      dni: map['dni'],
      nombres: map['nombres'],
      apellidos: map['apellidos'],
      fechaNacimiento: map['fecha_nacimiento'],
      edad: map['edad'],
      fechaEjecVivio: map['fecha_ejec_vivio'],
      ministerio: map['ministerio'],
      direccion: map['direccion'] ?? '',
      email: map['email'] ?? '',
      celular: map['celular'],
      fechaRegistro: map['fecha_registro'],
      estado: map['estado'] ?? 'PENDIENTE_ENVIO',
      loteEnvio: map['lote_envio'],
      asisteIacymPc: map['asiste_iacym_pc'],
      iglesiaAsiste: map['iglesia_asiste'],
    );
  }

  Servidor copyWith({
    int? id,
    String? dni,
    String? nombres,
    String? apellidos,
    String? fechaNacimiento,
    int? edad,
    String? fechaEjecVivio,
    String? ministerio,
    String? direccion,
    String? email,
    String? celular,
    String? fechaRegistro,
    String? estado,
    String? loteEnvio,
    String? asisteIacymPc,
    String? iglesiaAsiste,
  }) {
    return Servidor(
      id: id ?? this.id,
      dni: dni ?? this.dni,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      edad: edad ?? this.edad,
      fechaEjecVivio: fechaEjecVivio ?? this.fechaEjecVivio,
      ministerio: ministerio ?? this.ministerio,
      direccion: direccion ?? this.direccion,
      email: email ?? this.email,
      celular: celular ?? this.celular,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      estado: estado ?? this.estado,
      loteEnvio: loteEnvio ?? this.loteEnvio,
      asisteIacymPc: asisteIacymPc ?? this.asisteIacymPc,
      iglesiaAsiste: iglesiaAsiste ?? this.iglesiaAsiste,
    );
  }
}
