import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class NudronChartMap {
  final Map<int, Map<int, Map<int, NudronChartData2>>> _dataMap = {};

  NudronChartMap(List<NudronChartData> chartData) {
    _initializeDataMap(chartData);
  }

  isDataMapEmpty() {
    return _dataMap.isEmpty;
  }

  DateTime _parseDate(String dateString) {
    try {
      return DateFormat('d-M-yyyy').parse(dateString);
    } catch (e) {
      throw FormatException('Invalid date format: $dateString');
    }
  }

  void _initializeDataMap(List<NudronChartData> chartData) {
    // Pre-initialize the structure with zeros for all possible dates
    for (var entry in chartData) {
      DateTime date = _parseDate(entry.day);
      int year = date.year;

      if (!_dataMap.containsKey(year)) {
        _dataMap[year] = {};
        for (int month = 1; month <= 12; month++) {
          _dataMap[year]![month] = {};
          int daysInMonth = DateTime(year, month + 1, 0).day;
          for (int day = 1; day <= daysInMonth; day++) {
            _dataMap[year]![month]![day] =
                const NudronChartData2(usage: 0, alerts: 0);
          }
        }
      }
      int month = date.month;
      int day = date.day;
      // Update the map with actual data
      _dataMap[year]![month]![day] =
          NudronChartData2(usage: entry.usage, alerts: entry.alerts);
    }
  }

  List<int> getYearKeys() {
    return _dataMap.keys.toList();
  }

  // Method to get the data for a specific day
  NudronChartData2? getDayData(int year, int month, int day) {
    return _dataMap[year]?[month]?[day];
  }

  NudronChartData2 getMonthData(int year, int month) {
    int totalUsage = 0;
    int totalAlerts = 0;

    Map<int, NudronChartData2>? monthData = _dataMap[year]?[month];
    if (monthData != null) {
      for (var dayData in monthData.values) {
        totalUsage += dayData.usage;
        totalAlerts += dayData.alerts;
      }
    }
    return NudronChartData2(usage: totalUsage, alerts: totalAlerts);
  }

  String getMonthName(int month) {
    // Create a date with the first day of the given month (the year doesn't matter here)
    DateTime date = DateTime(2020, month, 1);
    // Format the month as a three-letter string (e.g., Jan, Feb, Mar, etc.)
    return DateFormat.MMM().format(date);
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

class NudronChartData extends Equatable {
  final String day;
  final int usage;
  final int alerts;

  const NudronChartData(
      {required this.day, required this.usage, required this.alerts});

  factory NudronChartData.fromList(List<dynamic> data) {
    return NudronChartData(
      day: data[0],
      usage: data[1].toInt(),
      alerts: data[2],
    );
  }

  printClass() {
    if (kDebugMode) {
      print('NudronChartData: day: $day, usage: $usage, alerts: $alerts');
    }
  }

  @override
  List<Object?> get props => [day, usage, alerts];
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
