import 'package:flutter/services.dart';

class StampsService {
  static const MethodChannel _channel = MethodChannel('com.example.stamps/channel');

  /// Inicia la captura de documentos con Stamps SDK
  /// [documentType] - Tipo de documento (1 = ID/Passport, 2 = Otro)
  /// Retorna un mapa con las URIs de las imágenes capturadas
  static Future<Map<String, dynamic>> startStampsCapture({int documentType = 1}) async {
    try {
      final result = await _channel.invokeMethod('startStampsCapture', {
        'documentType': documentType,
      });

      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }

      throw Exception('Formato de respuesta inválido');
    } on PlatformException catch (e) {
      throw Exception('Error en Stamps: ${e.message}');
    } catch (e) {
      throw Exception('Error desconocido: $e');
    }
  }
}
