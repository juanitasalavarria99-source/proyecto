class MLService {
  bool _isLoaded = false;
//predice sin internt 

  // Simula carga del modelo
  Future<void> loadModel() async {
    await Future.delayed(const Duration(seconds: 1));
    _isLoaded = true;
  }

  // Predicción simulada
  Map<String, dynamic> predict(List<double> input) {
    if (!_isLoaded) {
      throw Exception('Modelo no cargado');
    }

    final labels = ['Setosa', 'Versicolor', 'Virginica'];

    // Selección simulada basada en el primer valor
    final index = input[0].floor() % 3;
    final label = labels[index];

    // Confianza entre 70% y 100%
    final confidence = 0.7 + (input[1] % 0.3);

    return {
      'label': label,
      'confidence': confidence,
    };
  }

  void dispose() {
  }
}
