import 'package:flutter/material.dart';
import '../ml_service.dart';
import '../database_helper.dart';

class PredictScreen extends StatefulWidget {
  final MLService mlService;

  const PredictScreen({Key? key, required this.mlService}) : super(key: key);

  @override
  _PredictScreenState createState() => _PredictScreenState();
}

class _PredictScreenState extends State<PredictScreen> {
  final TextEditingController _slController = TextEditingController();
  final TextEditingController _swController = TextEditingController();
  final TextEditingController _plController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();

  String? _prediction;
  double? _confidence;
  bool _isLoading = false;

  Future<void> _predict() async {
    if (_slController.text.isEmpty ||
        _swController.text.isEmpty ||
        _plController.text.isEmpty ||
        _pwController.text.isEmpty) {
      _showSnack('Completa todos los campos 🌸', Colors.orange);
      return;
    }

    setState(() {
      _isLoading = true;
      _prediction = null;
      _confidence = null;
    });

    try {
      final input = [
        double.parse(_slController.text),
        double.parse(_swController.text),
        double.parse(_plController.text),
        double.parse(_pwController.text),
      ];

      final result = widget.mlService.predict(input);

      await DatabaseHelper.instance.insertPrediction({
        'created_at': DateTime.now().toIso8601String(),
        'sl': input[0],
        'sw': input[1],
        'pl': input[2],
        'pw': input[3],
        'label': result['label'],
        'confidence': result['confidence'],
        'synced': 0,
      });

      setState(() {
        _prediction = result['label'];
        _confidence = result['confidence'];
      });

      _showSnack('Predicción guardada 💖', Colors.pinkAccent);
    } catch (e) {
      _showSnack('Error: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Color _getFlowerColor(String label) {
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

  IconData _getFlowerIcon(String label) {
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
  void dispose() {
    _slController.dispose();
    _swController.dispose();
    _plController.dispose();
    _pwController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF9A9E), Color(0xFFFAD0C4)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // HEADER
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    children: const [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.local_florist, size: 45, color: Colors.pinkAccent),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Predicción Iris 🌷',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 5),
                      Text('Ingresa las medidas de la flor', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // FORM
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(color: Colors.pink.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: Column(
                    children: [
                      _input(_slController, 'Sepal Length (cm)', Icons.straighten),
                      _input(_swController, 'Sepal Width (cm)', Icons.width_normal),
                      _input(_plController, 'Petal Length (cm)', Icons.straighten),
                      _input(_pwController, 'Petal Width (cm)', Icons.width_normal),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _predict,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.pinkAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text('🌸 PREDECIR 🌸', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),

                // RESULT
                if (_prediction != null) ...[
                  const SizedBox(height: 25),
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getFlowerColor(_prediction!).withOpacity(0.8),
                          _getFlowerColor(_prediction!),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(color: _getFlowerColor(_prediction!).withOpacity(0.5), blurRadius: 20),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          child: Icon(_getFlowerIcon(_prediction!), size: 45, color: _getFlowerColor(_prediction!)),
                        ),
                        const SizedBox(height: 15),
                        const Text('Resultado 💖', style: TextStyle(color: Colors.white, fontSize: 18)),
                        const SizedBox(height: 6),
                        Text(
                          _prediction!.toUpperCase(),
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Confianza: ${(_confidence! * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.pinkAccent),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}
