import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/health_record_provider.dart';
import '../../models/health_record.dart';
import 'add_record_screen.dart';

class HealthRecordsListScreen extends StatefulWidget {
  const HealthRecordsListScreen({super.key});

  @override
  State<HealthRecordsListScreen> createState() => _HealthRecordsListScreenState();
}

class _HealthRecordsListScreenState extends State<HealthRecordsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchDate = '';
  DateTime? _selectedFilterDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HealthRecordProvider>(context, listen: false).loadRecords();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectFilterDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedFilterDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedFilterDate = picked;
        _searchDate = DateFormat('yyyy-MM-dd').format(picked);
        _searchController.text = _searchDate;
      });
    }
  }

  void _clearFilter() {
    setState(() {
      _searchDate = '';
      _selectedFilterDate = null;
      _searchController.clear();
    });
  }

  Future<void> _deleteRecord(HealthRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Record'),
        content: Text('Are you sure you want to delete the record for ${record.date}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Provider.of<HealthRecordProvider>(context, listen: false).deleteRecord(record.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Record deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting record: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search/Filter Section
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.teal.shade50,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Filter by Date',
                    hintText: 'YYYY-MM-DD or tap to select',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchDate.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearFilter,
                          )
                        : IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _selectFilterDate(context),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  readOnly: true,
                  onTap: () => _selectFilterDate(context),
                ),
                if (_searchDate.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Showing records for: ${DateFormat('EEEE, MMMM d, yyyy').format(_selectedFilterDate!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.teal.shade700,
                        ),
                  ),
                ],
              ],
            ),
          ),

          // Records List
          Expanded(
            child: Consumer<HealthRecordProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                List<HealthRecord> displayRecords = provider.records;

                // Apply filter if search date is set
                if (_searchDate.isNotEmpty) {
                  displayRecords = displayRecords.where((record) => record.date == _searchDate).toList();
                }

                if (displayRecords.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.health_and_safety_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchDate.isNotEmpty ? 'No records found for selected date' : 'No health records yet',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchDate.isNotEmpty
                              ? 'Try selecting a different date'
                              : 'Add your first health record!',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey.shade500,
                              ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadRecords(),
                  child: ListView.builder(
                    itemCount: displayRecords.length,
                    padding: const EdgeInsets.all(16.0),
                    itemBuilder: (context, index) {
                      final record = displayRecords[index];
                      return _buildRecordCard(context, record);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecordScreen()),
          );
          if (result == true) {
            Provider.of<HealthRecordProvider>(context, listen: false).loadRecords();
          }
        },
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.add),
        label: const Text('Add Record'),
      ),
    );
  }

  Widget _buildRecordCard(BuildContext context, HealthRecord record) {
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(DateFormat('yyyy-MM-dd').parse(record.date));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddRecordScreen(record: record),
            ),
          );
          if (result == true) {
            Provider.of<HealthRecordProvider>(context, listen: false).loadRecords();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      formattedDate,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddRecordScreen(record: record),
                          ),
                        ).then((result) {
                          if (result == true) {
                            Provider.of<HealthRecordProvider>(context, listen: false).loadRecords();
                          }
                        });
                      } else if (value == 'delete') {
                        _deleteRecord(record);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      Icons.directions_walk,
                      'Steps',
                      record.steps.toString(),
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      Icons.local_fire_department,
                      'Calories',
                      record.calories.toString(),
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      Icons.water_drop,
                      'Water',
                      '${(record.water / 1000).toStringAsFixed(1)}L',
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      Icons.bedtime,
                      'Sleep',
                      '${record.sleep.toStringAsFixed(1)}h',
                      Colors.purple,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

