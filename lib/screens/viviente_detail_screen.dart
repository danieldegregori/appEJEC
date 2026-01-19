import 'package:flutter/material.dart';
import 'package:app_ejec/models/viviente.dart';

class VivienteDetailScreen extends StatelessWidget {
  final Viviente viviente;

  const VivienteDetailScreen({super.key, required this.viviente});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Viviente'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildSection('Datos Personales', [
              _buildItem('Apellidos y Nombres', viviente.apellidosNombres),
              _buildItem('DNI', viviente.dni ?? '-'),
              _buildItem('Edad', '${viviente.edad} años'),
              _buildItem('Sexo', viviente.sexo),
              _buildItem('Fecha Nacimiento', viviente.fechaNacimiento),
              _buildItem('Lugar Nacimiento', viviente.lugarNacimiento),
              _buildItem('Vive con Papá', viviente.vivePapa),
              _buildItem('Vive con Mamá', viviente.viveMama),
              _buildItem('Vive con Otros', viviente.viveOtros),
              _buildItem('Ocupación', viviente.ocupacion),
              _buildItem('Profesión', viviente.profesion ?? '-'),
            ]),
            _buildSection('Contacto', [
              _buildItem('Dirección', viviente.direccion),
              _buildItem('Urbanización', viviente.urbanizacion ?? '-'),
              _buildItem('Distrito', viviente.distrito),
              _buildItem('Departamento', viviente.departamento),
              _buildItem('Celular', viviente.celular ?? '-'),
              _buildItem('Teléfono Fijo', viviente.telefonoFijo ?? '-'),
              _buildItem('Email', viviente.email ?? '-'),
              const Divider(),
              _buildItem('Apoderado', viviente.apoderadoNombre ?? '-'),
              _buildItem('Cel. Apoderado', viviente.apoderadoCelular ?? '-'),
              _buildItem('Parentesco', viviente.apoderadoParentesco ?? '-'),
            ]),
            _buildSection('Eclesiástico', [
              _buildItem('Fecha Conversión', viviente.fechaConversion ?? '-'),
              _buildItem('Fecha Bautismo', viviente.fechaBautismo ?? '-'),
              _buildItem('Estado Espiritual', viviente.estadoEspiritual ?? '-'),
              _buildItem('Asiste IACYM', viviente.asisteIacymPc ?? '-'),
              _buildItem('Iglesia', viviente.iglesiaAsiste ?? '-'),
            ]),
            _buildSection('Control EJEC', [
              _buildItem('ID Dispositivo', viviente.dispositivoId),
              _buildItem('Código Viviente', viviente.codigoViviente),
              _buildItem('Fecha Registro', viviente.fechaRegistro),
              _buildItem('Estado', viviente.estado),
              _buildItem('Lote Envío', viviente.loteEnvio ?? '-'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isSent = viviente.estado == 'ENVIADO';
    return Card(
      color: isSent ? Colors.blue[50] : Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: isSent ? Colors.blue : Colors.green,
              child: Icon(
                isSent ? Icons.check : Icons.access_time,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    viviente.apellidosNombres,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Estado: ${viviente.estado}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isSent ? Colors.blue[900] : Colors.green[900],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        const Divider(),
        const SizedBox(height: 8),
        ...children,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
