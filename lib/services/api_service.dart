import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator if localhost doesn't work
  static const String baseUrl = 'http://192.168.4.10:8080/EJEC/api';
  static const String apiToken = 'EJEC_M0B1L3_2026_SECURE_TOKEN_KV3';

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<bool> sendVivientes({
    required String dispositivoId,
    required String loteEnvio,
    required List<Map<String, dynamic>> data,
  }) async {
    return _sendData(
      endpoint: 'vivientes',
      dispositivoId: dispositivoId,
      loteEnvio: loteEnvio,
      data: data,
    );
  }

  Future<bool> sendServidores({
    required String dispositivoId,
    required String loteEnvio,
    required List<Map<String, dynamic>> data,
  }) async {
    return _sendData(
      endpoint: 'servidores',
      dispositivoId: dispositivoId,
      loteEnvio: loteEnvio,
      data: data,
    );
  }

  Future<bool> _sendData({
    required String endpoint,
    required String dispositivoId,
    required String loteEnvio,
    required List<Map<String, dynamic>> data,
  }) async {
    try {
      final url = '$baseUrl/$endpoint';
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-API-TOKEN': apiToken,
      };

      final body = jsonEncode({
        'dispositivo_id': dispositivoId,
        'lote_envio': loteEnvio,
        'data': data,
      });

      debugPrint('--- API REQUEST START ---');
      debugPrint('URL: $url');
      debugPrint('Headers: $headers');
      debugPrint('Body: $body');
      debugPrint('--- API REQUEST END ---');

      final response = await http
          .post(Uri.parse(url), headers: headers, body: body)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('ApiService Success ($endpoint): ${response.body}');
        return true;
      } else {
        debugPrint(
          'ApiService Error ($endpoint): ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint('ApiService Exception ($endpoint): $e');
      debugPrint('StackTrace: $stackTrace');
      return false;
    }
  }
}
