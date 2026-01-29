import 'package:flutter/material.dart';
import 'ml_service.dart';
import 'screens/predict_screen.dart';
import 'screens/history_screen.dart';
import 'screens/dashboard_screen.dart';
//coneccion de todas las paginas
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final mlService = MLService();
  await mlService.loadModel();

  runApp(MyApp(mlService: mlService));
}

class MyApp extends StatelessWidget {
  final MLService mlService;

  const MyApp({Key? key, required this.mlService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Iris ML App',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: HomeScreen(mlService: mlService),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatefulWidget {
  final MLService mlService;

  const HomeScreen({Key? key, required this.mlService}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      PredictScreen(mlService: widget.mlService),
      HistoryScreen(),
      DashboardScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.psychology), label: 'Predecir'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Historial'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Dashboard'),
        ],
      ),
    );
  }
}
