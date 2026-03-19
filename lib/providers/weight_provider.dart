import 'dart:io';
import 'dart:math';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weight_entry.dart';
import '../services/database_helper.dart';

enum UnitSystem { metric, imperial }

class WeightProvider with ChangeNotifier {
  List<WeightEntry> _entries = [];
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  double _height = 175.0; // cm
  double _goalWeight = 70.0; // kg
  UnitSystem _unitSystem = UnitSystem.metric;

  List<WeightEntry> get entries => _entries;
  double get height => _height;
  double get goalWeight => _goalWeight;
  UnitSystem get unitSystem => _unitSystem;
  bool get isInitialized => _isInitialized;

  double get currentWeight => _entries.isNotEmpty ? _entries.first.weight : 0.0;
  double get currentFat => (_entries.isNotEmpty && _entries.first.bodyFat != null) ? _entries.first.bodyFat! : 0.0;
  double get currentMuscle => (_entries.isNotEmpty && _entries.first.muscleMass != null) ? _entries.first.muscleMass! : 0.0;

  // Weight display values
  double get displayCurrentWeight => _convertToDisplay(currentWeight);
  double get displayGoalWeight => _convertToDisplay(_goalWeight);
  String get weightUnitLabel => _unitSystem == UnitSystem.metric ? 'kg' : 'lbs';
  String get heightUnitLabel => _unitSystem == UnitSystem.metric ? 'cm' : 'ft';

  // Trends & Statistics
  double get weeklyChange {
    if (_entries.length < 2) return 0.0;
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    final recentEntries = _entries.where((e) => e.date.isAfter(oneWeekAgo)).toList();
    if (recentEntries.length < 2) return 0.0;
    return recentEntries.first.weight - recentEntries.last.weight;
  }

  double get allTimeHigh => _entries.isEmpty ? 0.0 : _entries.map((e) => e.weight).reduce((a, b) => a > b ? a : b);
  double get allTimeLow => _entries.isEmpty ? 0.0 : _entries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);

  double get bmi {
    if (currentWeight == 0 || _height == 0) return 0.0;
    double heightInMeters = _height / 100;
    return currentWeight / (heightInMeters * heightInMeters);
  }

  String get bmiStatus {
    double b = bmi;
    if (b < 18.5) return 'Underweight';
    if (b < 25) return 'Normal';
    if (b < 30) return 'Overweight';
    return 'Obese';
  }

  List<String> get healthInsights {
    List<String> insights = [];
    if (bmi > 25) {
      insights.add("Your BMI is in the overweight range. Aim for a 5-10% weight loss to significantly improve health.");
    } else if (bmi < 18.5 && bmi > 0) {
      insights.add("Tracking your muscle mass might be beneficial as you are in the underweight range.");
    } else if (bmi > 0) {
      insights.add("Great job maintaining a healthy BMI! focus on core strength.");
    }

    if (currentFat > 25) {
      insights.add("High body fat can increase health risks. Consider adding more resistance training.");
    }

    if (weeklyChange < -1.0) {
        insights.add("You're losing weight fast (over 1kg/week). Ensure you're getting enough protein.");
    } else if (weeklyChange > 0.5) {
        insights.add("Weight is up slightly this week. Check your salt intake or stress levels.");
    } else {
        insights.add("Consistent progress! Water intake is key to metabolism.");
    }

    return insights;
  }

  double get progressToGoal {
    if (_entries.length < 2 || _goalWeight == 0) return 0.0;
    double startWeight = _entries.last.weight;
    double totalChangeNeeded = (startWeight - _goalWeight).abs();
    double currentChange = (startWeight - currentWeight).abs();
    if (totalChangeNeeded == 0) return 1.0;
    return (currentChange / totalChangeNeeded).clamp(0.0, 1.0);
  }

  double get weightRemaining => (currentWeight - _goalWeight).abs();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _height = _prefs.getDouble('height') ?? 175.0;
    _goalWeight = _prefs.getDouble('goalWeight') ?? 70.0;
    _unitSystem = UnitSystem.values[_prefs.getInt('unitSystem') ?? 0];
    await fetchEntries();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> fetchEntries() async {
    _entries = await _dbHelper.getEntries();
    notifyListeners();
  }

  Future<void> addEntry(double weight, DateTime date, {String? note, double? fat, double? muscle, double? waist, double? neck}) async {
    double weightInKg = _unitSystem == UnitSystem.imperial ? weight / 2.20462 : weight;
    
    // Auto-calculate fat if waist/neck provided but fat is not
    double? calculatedFat = fat;
    if (fat == null && waist != null && neck != null) {
      // Very simplified US Navy method logic for demonstration
       calculatedFat = 86.010 * log10(waist - neck) - 70.041 * log10(_height) + 36.76;
       if (calculatedFat < 5) calculatedFat = 5;
    }

    final entry = WeightEntry(
      weight: weightInKg, 
      date: date, 
      note: note,
      bodyFat: calculatedFat,
      muscleMass: muscle,
      waist: waist,
      neck: neck,
    );
    await _dbHelper.insertEntry(entry);
    await fetchEntries();
  }

  Future<void> deleteEntry(int id) async {
    await _dbHelper.deleteEntry(id);
    await fetchEntries();
  }

  Future<void> setHeight(double height) async {
    _height = height;
    await _prefs.setDouble('height', height);
    notifyListeners();
  }

  Future<void> setGoalWeight(double goal) async {
    double goalInKg = _unitSystem == UnitSystem.imperial ? goal / 2.20462 : goal;
    _goalWeight = goalInKg;
    await _prefs.setDouble('goalWeight', goalInKg);
    notifyListeners();
  }

  Future<void> setUnitSystem(UnitSystem system) async {
    _unitSystem = system;
    await _prefs.setInt('unitSystem', system.index);
    notifyListeners();
  }

  double _convertToDisplay(double weightInKg) {
    return _unitSystem == UnitSystem.imperial ? weightInKg * 2.20462 : weightInKg;
  }
  
  double log10(num x) => log(x) / ln10;

  Future<void> exportToCsv() async {
    List<List<dynamic>> rows = [];
    rows.add(["Date", "Weight (kg)", "Body Fat (%)", "Muscle (kg)", "Note"]);
    for (var entry in _entries) {
      rows.add([
        entry.date.toIso8601String(),
        entry.weight.toStringAsFixed(2),
        entry.bodyFat?.toStringAsFixed(1) ?? "",
        entry.muscleMass?.toStringAsFixed(1) ?? "",
        entry.note ?? ""
      ]);
    }

    String csvData = csv.encode(rows);
    final directory = await getApplicationDocumentsDirectory();
    final pathOfTheFileToWrite = "${directory.path}/weight_history.csv";
    File file = File(pathOfTheFileToWrite);
    await file.writeAsString(csvData);
    
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(pathOfTheFileToWrite)],
        text: 'Weight History Export',
      ),
    );
  }
}
