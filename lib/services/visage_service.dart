import 'package:flutter/services.dart';

class VisageService {
  static const MethodChannel _channel = MethodChannel('com.example.visage/channel');

  /// Inicia la detección facial y liveness con Visage SDK
  /// Retorna un mapa con el URI del video capturado
  static Future<Map<String, dynamic>> startVisageDetection() async {
    try {
      final result = await _channel.invokeMethod('startVisageDetection');

      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }

      throw Exception('Formato de respuesta inválido');
    } on PlatformException catch (e) {
      throw Exception('Error en Visage: ${e.message}');
    } catch (e) {
      throw Exception('Error desconocido: $e');
    }
  }
}
