import 'dart:convert';
import 'package:http/http.dart' as http;
import 'database_helper.dart';
//envia los datos al servidor
class SyncService {
  final String baseUrl;
  final DatabaseHelper _dbService = DatabaseHelper.instance;

  SyncService({this.baseUrl = 'http://10.251.41.173:5000'});


  Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> syncPredictions() async {
    try {
      final unsynced = await _dbService.getUnsyncedPredictions();
      int synced = 0;
      int failed = 0;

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
            await _dbService.markAsSynced(prediction['id']);
            synced++;
          } else {
            failed++;
          }
        } catch (e) {
          failed++;
        }
      }

      return {
        'success': failed == 0,
        'synced': synced,
        'failed': failed,
        'total': unsynced.length,
        'message': failed == 0
            ? 'Todas las predicciones sincronizadas correctamente.'
            : '$synced sincronizadas, $failed fallidas.'
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
        'message': 'Error durante la sincronización: ${e.toString()}',
      };
    }
  }
}
