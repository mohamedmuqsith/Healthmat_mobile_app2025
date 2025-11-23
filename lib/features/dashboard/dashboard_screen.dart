import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/health_record_provider.dart';
import '../../models/health_record.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTodayData();
    });
  }

  Future<void> _loadTodayData() async {
    final provider = Provider.of<HealthRecordProvider>(context, listen: false);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    await provider.getTodayRecords(today);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HealthRecordProvider>(context);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('HealthMate Dashboard'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<List<HealthRecord>>(
        future: provider.getTodayRecords(today),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final todayRecords = snapshot.data ?? [];
          int totalSteps = 0;
          int totalCalories = 0;
          int totalWater = 0;
          double totalSleep = 0.0;

          for (var record in todayRecords) {
            totalSteps += record.steps;
            totalCalories += record.calories;
            totalWater += record.water;
            totalSleep += record.sleep;
          }

          return RefreshIndicator(
            onRefresh: () async {
              await provider.loadRecords();
              setState(() {});
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Today',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.teal.shade900,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formattedDate,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.teal.shade700,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary Cards
                  _buildSummaryCard(
                    context,
                    icon: Icons.directions_walk,
                    title: 'Steps',
                    value: totalSteps.toString(),
                    color: Colors.green,
                    unit: 'steps',
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    context,
                    icon: Icons.local_fire_department,
                    title: 'Calories',
                    value: totalCalories.toString(),
                    color: Colors.red,
                    unit: 'kcal',
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    context,
                    icon: Icons.water_drop,
                    title: 'Water Intake',
                    value: (totalWater / 1000).toStringAsFixed(1),
                    color: Colors.blue,
                    unit: 'L',
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    context,
                    icon: Icons.bedtime,
                    title: 'Sleep',
                    value: totalSleep.toStringAsFixed(1),
                    color: Colors.purple,
                    unit: 'hours',
                  ),
                  const SizedBox(height: 24),

                  // Today's Records
                  if (todayRecords.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.health_and_safety,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No records for today',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add your first health record!',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Records",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        ...todayRecords.map((record) => _buildRecordCard(context, record)),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        unit,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, HealthRecord record) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.directions_walk, size: 16, color: Colors.green),
                      const SizedBox(width: 4),
                      Text('${record.steps} steps'),
                      const SizedBox(width: 16),
                      Icon(Icons.local_fire_department, size: 16, color: Colors.red),
                      const SizedBox(width: 4),
                      Text('${record.calories} kcal'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.water_drop, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text('${record.water} ml'),
                      const SizedBox(width: 16),
                      Icon(Icons.bedtime, size: 16, color: Colors.purple),
                      const SizedBox(width: 4),
                      Text('${record.sleep.toStringAsFixed(1)} hrs'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

