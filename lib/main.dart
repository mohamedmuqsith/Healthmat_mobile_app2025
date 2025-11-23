import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/health_record_provider.dart';
import 'database/database_helper.dart';
import 'models/health_record.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/health_records/health_records_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database and add dummy data
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database;
  await _initializeDummyData(dbHelper);
  
  runApp(const MyApp());
}

Future<void> _initializeDummyData(DatabaseHelper dbHelper) async {
  // Check if data already exists
  final existingRecords = await dbHelper.getAllHealthRecords();
  if (existingRecords.isNotEmpty) {
    return; // Don't add dummy data if records already exist
  }

  // Add dummy records for the past 7 days
  final now = DateTime.now();
  final dummyData = [
    {'steps': 8500, 'calories': 320, 'water': 2000, 'sleep': 7.5},
    {'steps': 10200, 'calories': 450, 'water': 2500, 'sleep': 8.0},
    {'steps': 7200, 'calories': 280, 'water': 1800, 'sleep': 6.5},
    {'steps': 11500, 'calories': 520, 'water': 3000, 'sleep': 7.0},
    {'steps': 9800, 'calories': 410, 'water': 2200, 'sleep': 8.5},
    {'steps': 13200, 'calories': 580, 'water': 3500, 'sleep': 7.5},
    {'steps': 10500, 'calories': 470, 'water': 2800, 'sleep': 7.0},
  ];

  for (int i = 0; i < dummyData.length; i++) {
    final date = now.subtract(Duration(days: i));
    final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    
    await dbHelper.insertHealthRecord(
      HealthRecord(
        date: dateString,
        steps: dummyData[i]['steps'] as int,
        calories: dummyData[i]['calories'] as int,
        water: dummyData[i]['water'] as int,
        sleep: dummyData[i]['sleep'] as double,
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HealthRecordProvider()..loadRecords(),
      child: MaterialApp(
        title: 'HealthMate',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const HealthRecordsListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_outlined),
            selectedIcon: Icon(Icons.list),
            label: 'Records',
          ),
        ],
      ),
    );
  }
}
