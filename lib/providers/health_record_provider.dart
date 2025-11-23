import 'package:flutter/foundation.dart';
import '../models/health_record.dart';
import '../database/database_helper.dart';

class HealthRecordProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<HealthRecord> _records = [];
  bool _isLoading = false;

  List<HealthRecord> get records => _records;
  bool get isLoading => _isLoading;

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();

    try {
      _records = await _dbHelper.getAllHealthRecords();
    } catch (e) {
      debugPrint('Error loading records: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRecord(HealthRecord record) async {
    try {
      await _dbHelper.insertHealthRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error adding record: $e');
      rethrow;
    }
  }

  Future<void> updateRecord(HealthRecord record) async {
    try {
      await _dbHelper.updateHealthRecord(record);
      await loadRecords();
    } catch (e) {
      debugPrint('Error updating record: $e');
      rethrow;
    }
  }

  Future<void> deleteRecord(int id) async {
    try {
      await _dbHelper.deleteHealthRecord(id);
      await loadRecords();
    } catch (e) {
      debugPrint('Error deleting record: $e');
      rethrow;
    }
  }

  Future<List<HealthRecord>> searchByDate(String date) async {
    try {
      return await _dbHelper.getHealthRecordsByDate(date);
    } catch (e) {
      debugPrint('Error searching records: $e');
      return [];
    }
  }

  Future<List<HealthRecord>> getTodayRecords(String today) async {
    try {
      return await _dbHelper.getTodayRecords(today);
    } catch (e) {
      debugPrint('Error getting today records: $e');
      return [];
    }
  }
}

