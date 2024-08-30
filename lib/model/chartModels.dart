import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class NudronChartMap {
  final Map<int, Map<int, Map<int, NudronChartData2>>> _dataMap = {};

  NudronChartMap(List<List<dynamic>> chartData) {
    _initializeDataMap(chartData);
  }

  List<int> getYearKeys() {
    return _dataMap.keys.toList();
  }

  String getMonthName(int month) {
    DateTime date = DateTime(2020, month, 1);
    return DateFormat.MMM().format(date);
  }

  void _initializeDataMap(List<List<dynamic>> chartData) {
    // Step 1: Pre-initialize the data structure for the provided years and months
    final years = chartData.map((entry) => _parseDate(entry[0]).year).toSet();
    for (var year in years) {
      if (!_dataMap.containsKey(year)) {
        _dataMap[year] = {};
        for (int month = 1; month <= 12; month++) {
          final daysInMonth = DateTime(year, month + 1, 0).day;
          _dataMap[year]![month] = {
            for (int day = 1; day <= daysInMonth; day++)
              day: const NudronChartData2(usage: 0, alerts: 0)
          };
        }
      }
    }

    // Step 2: Update the data structure with actual data
    for (var entry in chartData) {
      final date = _parseDate(entry[0]);
      final year = date.year;
      final month = date.month;
      final day = date.day;

      _dataMap[year]![month]![day] = NudronChartData2(
        usage: entry[1].toInt(),
        alerts: entry[2],
      );
    }
  }

  // Method to retrieve data for a specific day
  NudronChartData2? getDayData(int year, int month, int day) {
    return _dataMap[year]?[month]?[day];
  }

  // Example method to get aggregated data for a month
  NudronChartData2 getMonthData(int year, int month) {
    int totalUsage = 0;
    int totalAlerts = 0;

    final monthData = _dataMap[year]?[month];
    if (monthData != null) {
      for (var dayData in monthData.values) {
        totalUsage += dayData.usage;
        totalAlerts += dayData.alerts;
      }
    }
    return NudronChartData2(usage: totalUsage, alerts: totalAlerts);
  }

  DateTime _parseDate(String dateString) {
    try {
      return DateFormat('d-M-yyyy').parse(dateString);
    } catch (e) {
      throw FormatException('Invalid date format: $dateString');
    }
  }

  printClass() {
    if (kDebugMode) {
      for (var year in _dataMap.keys) {
        print('Year: $year');
        for (var month in _dataMap[year]!.keys) {
          print('Month: $month');
          for (var day in _dataMap[year]![month]!.keys) {
            print(
                'Day: $day, Usage: ${_dataMap[year]![month]![day]!.usage}, Alerts: ${_dataMap[year]![month]![day]!.alerts}');
          }
        }
      }
    }
  }
}

class NudronChartData2 {
  final int usage;
  final int alerts;

  const NudronChartData2({required this.usage, required this.alerts});
}

class Entries {
  Entries({
    required this.alerts,
    required this.usages,
    required this.x,
    required this.x2,
  });

  final int alerts;
  final int usages;
  final String
      x; // Day of the month or // Month (with special marking for the current month)
  final String x2; // Year

  // Debugging print function
  void printClass() {
    print('alerts: $alerts');
    print('usages: $usages');
    print('day: $x');
    print('year: $x2');
  }
}
