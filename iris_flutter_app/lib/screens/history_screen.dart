import 'package:flutter/material.dart';
import '../database_helper.dart';
import '../sync_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _predictions = [];
  bool _isLoading = true;
  bool _isSyncing = false;
  final SyncService _syncService = SyncService();
  int _unsyncedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);

    final predictions = await DatabaseHelper.instance.getAllPredictions();
    final unsynced = await DatabaseHelper.instance.getUnsyncedPredictions();

    setState(() {
      _predictions = predictions;
      _unsyncedCount = unsynced.length;
      _isLoading = false;
    });
  }

  Future<void> _syncToServer() async {
    setState(() => _isSyncing = true);

    final result = await _syncService.syncPredictions();

    setState(() => _isSyncing = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(result['success'] ? Icons.favorite : Icons.warning, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(result['message'])),
          ],
        ),
        backgroundColor: result['success'] ? Colors.pinkAccent : Colors.deepOrange,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );

    if (result['success']) _loadHistory();
  }

  Color _getLabelColor(String label) {
    switch (label.toLowerCase()) {
      case 'setosa':
        return Colors.pinkAccent;
      case 'versicolor':
        return Colors.purpleAccent;
      case 'virginica':
        return Colors.deepPurple;
      default:
        return Colors.pink;
    }
  }

  IconData _getLabelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'setosa':
        return Icons.local_florist;
      case 'versicolor':
        return Icons.spa;
      case 'virginica':
        return Icons.eco;
      default:
        return Icons.favorite;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(' Historial de Predicciones 🌷'),
        backgroundColor: Colors.pinkAccent,
        actions: [
          if (_unsyncedCount > 0)
            IconButton(
              icon: _isSyncing
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cloud_upload),
              onPressed: _isSyncing ? null : _syncToServer,
            ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadHistory),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE4EC), Color(0xFFFFF1F6)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_unsyncedCount > 0)
                    Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9A9E), Color(0xFFFAD0C4)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.withOpacity(0.4),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_off, color: Colors.white),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$_unsyncedCount predicción${_unsyncedCount > 1 ? "es" : ""} sin sincronizar 💔',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _isSyncing ? null : _syncToServer,
                            icon: const Icon(Icons.sync),
                            label: const Text('SYNC'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.pinkAccent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: _predictions.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.sentiment_dissatisfied, size: 80, color: Colors.pink),
                                SizedBox(height: 12),
                                Text('No hay predicciones aún 💔', style: TextStyle(fontSize: 18)),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _predictions.length,
                            itemBuilder: (context, index) {
                              final p = _predictions[index];
                              final label = p['label'];
                              final confidence = p['confidence'] as double;
                              final createdAt = DateTime.parse(p['created_at']);
                              final synced = p['synced'] == 1;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.pink.withOpacity(0.15),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    radius: 26,
                                    backgroundColor: _getLabelColor(label),
                                    child: Icon(_getLabelIcon(label), color: Colors.white),
                                  ),
                                  title: Row(
                                    children: [
                                      Text(label.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 8),
                                      if (!synced)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.orange,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Text('Sin sync', style: TextStyle(color: Colors.white, fontSize: 11)),
                                        ),
                                    ],
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text('Confianza: ${(confidence * 100).toStringAsFixed(1)}%'),
                                      Text('SL:${p['sl']}  SW:${p['sw']}  PL:${p['pl']}  PW:${p['pw']}', style: const TextStyle(fontSize: 12)),
                                      Text(
                                        '${createdAt.day}/${createdAt.month}/${createdAt.year}  ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}',
                                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                  trailing: Icon(
                                    synced ? Icons.favorite : Icons.favorite_border,
                                    color: synced ? Colors.pinkAccent : Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
