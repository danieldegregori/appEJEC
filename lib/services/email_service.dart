import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class EmailService {
  static const String _recipientEmail = 'dnlfroz@gmail.com';

  Future<bool> sendCSVByEmail({
    required String csvPath,
    required int recordCount,
    required String loteId,
    String type = 'Vivientes',
  }) async {
    final now = DateTime.now();
    final dateStr = DateFormat('dd-MM-yyyy HH:mm').format(now);

    final subject = 'EJEC - Registro de $type - Lote $loteId';
    final body =
        '''
Hola,

Se adjunta archivo CSV con $recordCount registro(s) de $type del EJEC.

Detalles del envío:
- Lote: $loteId
- Fecha: $dateStr
- Total de registros: $recordCount

Para: $_recipientEmail

Saludos,
EJEC Registro App
''';

    try {
      final result = await Share.shareXFiles(
        [XFile(csvPath)],
        subject: subject,
        text: body,
      );

      return result.status == ShareResultStatus.success;
    } catch (e) {
      throw Exception('Error al compartir el archivo: $e');
    }
  }
}
