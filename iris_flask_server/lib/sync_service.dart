import 'dart:convert';
import 'package:http/http.dart' as http;
import 'database_helper.dart';

class SyncService {
  // Cambiar por tu IP local si es necesario
  static const String baseUrl = 'http://localhost:5000';

  Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      print('Error checking health: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> syncPredictions() async {
    try {
      // Obtener predicciones no sincronizadas
      final unsynced = await DatabaseHelper.instance.getUnsyncedPredictions();

      if (unsynced.isEmpty) {
        return {
          'success': true,
          'synced': 0,
          'message': 'No hay predicciones pendientes de sincronizar',
        };
      }

      int syncedCount = 0;
      List<String> errors = [];

      // Enviar cada predicción al servidor
      for (var prediction in unsynced) {
        try {
          final response = await http.post(
            Uri.parse('$baseUrl/predict-log'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'created_at': prediction['created_at'],
              'sl': prediction['sl'],
              'sw': prediction['sw'],
              'pl': prediction['pl'],
              'pw': prediction['pw'],
              'label': prediction['label'],
              'confidence': prediction['confidence'],
            }),
          );

          if (response.statusCode == 200) {
            // Marcar como sincronizado en la base de datos local
            await DatabaseHelper.instance.markAsSynced(prediction['id']);
            syncedCount++;
          } else {
            errors.add('Error en predicción ${prediction['id']}');
          }
        } catch (e) {
          errors.add('Error: $e');
        }
      }

      return {
        'success': syncedCount > 0,
        'synced': syncedCount,
        'total': unsynced.length,
        'errors': errors,
        'message': 'Se sincronizaron $syncedCount de ${unsynced.length} predicciones',
      };
    } catch (e) {
      return {
        'success': false,
        'synced': 0,
        'message': 'Error de sincronización: $e',
      };
    }
  }

  Future<Map<String, dynamic>?> getServerStats() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/stats'));
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error getting server stats: $e');
      return null;
    }
  }
}