import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../main.dart';
import 'custom_exception.dart';
import 'loginPostRequests.dart';

class DataPostRequests {
  static const String portalUrl = 'https://api.nudron.com/prod/portal';
  static const String nf1Url = '$portalUrl/nf1';
  static const String nf3Url = '$portalUrl/nf3';
  static const String wm1Url = 'https://api.nudron.com/prod/dashboard/wm1';
  static FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  static getIconNamesForAlerts(int index) {
    switch (index) {
      case 0:
        return "Empty Pipe";
      case 1:
        return "No Consumption";
      case 2:
        return "Reverse Flow";
      case 3:
        return "Leak Flow";
      case 4:
        return "Continuos Flow";
      case 5:
        return "Burst Pipe";
      case 6:
        return "Max Flow";
      case 7:
        return "Freeze";
      default:
        return "RFU";
    }
  }

  static getIconNamesForStatus(int index) {
    switch (index) {
      case 1:
        return "Low Bat";
      case 2:
        return "Bad Temp";
      case 3:
        return "Motion";
      case 7:
        return "Air in Pipe";
      default:
        return "RFU";
    }
  }

  static Future<void> printJson(Map<dynamic, dynamic> data, int number) async {
    // Convert map to JSON string
    String jsonString = jsonEncode(data);

    // Check if the JSON string is too long for the console
    if (jsonString.length > 1000) {
      // Print in chunks
      const int chunkSize = 1000;
      for (int i = 0; i < jsonString.length; i += chunkSize) {
        print(jsonString.substring(
            i,
            i + chunkSize > jsonString.length
                ? jsonString.length
                : i + chunkSize));
      }
    } else {
      // Print directly if the string is short enough
      print(jsonString);
    }

    // Dummy wait for 2 seconds
    await Future.delayed(const Duration(seconds: 2));
  }

  static getDummyFilters() async{
    await Future.delayed(const Duration(seconds: 2));
    return '''[
    [
        "Trends",
        [
            "Building",
            "Floor",
            "Device"
        ],
        {
            "Gitaneel Arcade": {
                "1st Floor": [
                    "Main"
                ],
                "3rd Floor": [
                    "Main Line",
                    "Main"
                ],
                "4th Floor": [
                    "Main Line",
                    "Main"
                ],
                "5&6 Floor": [
                    "Flush Line",
                    "Flush",
                    "Domestic Line",
                    "Main"
                ],
                "Basement": [
                    "Main"
                ],
                "Basement Floor": [
                    "Main Line"
                ],
                "Ground Floor": [
                    "Main",
                    "Main Line"
                ]
            },
            
            
                        "Gitaneel Arcade22": {
                "1st Floor": [
                    "Main"
                ],
                "3rd Floor": [
                    "Main Line",
                    "Main"
                ],
                "4th Floor": [
                    "Main Line",
                    "Main"
                ],
                "5&6 Floor": [
                    "Flush Line",
                    "Flush",
                    "Domestic Line",
                    "Main"
                ],
                "Basement": [
                    "Main"
                ],
                "Basement Floor": [
                    "Main Line"
                ],
                "Ground Floor": [
                    "Main",
                    "Main Line"
                ]
            }
        }
    ],
    [
        "Summary",
        "200<10:15<20:25<30:40<50"
    ]
]''';
  }

  static Future<dynamic> getFilters({required String project}) async {
    String body = "00$project";
    // final response =
    //     await _makeRequest(body, url: wm1Url, contenttype: 'application/json');
    final response = await getDummyFilters();
    return jsonDecode(response);
  }

  static Future<dynamic> getChartData(
      {required String project, required List<String> selectedLevels}) async {
    String body = "01$project|${selectedLevels.join('>')}";
    final response =
        await _makeRequest(body, url: wm1Url, contenttype: 'application/json');
    return jsonDecode(response);
  }

  static Future<dynamic> getBillingData(
      {required String project, required int monthNumber}) async {
    String body = "02$project|$monthNumber";
    final response =
        await _makeRequest(body, url: wm1Url, contenttype: 'application/json');
    return jsonDecode(response);
  }

  static Future<dynamic> setBillingFormula(
      {required String project, required String formulaString}) async {
    String body = "03$project|$formulaString";
    final response =
        await _makeRequest(body, url: wm1Url, contenttype: 'application/json');
    return jsonDecode(response);
  }

  static Future<String> _makeRequest(String requestBody,
      {String url = wm1Url, Duration? timeout, String? contenttype}) async {
    DateTime now = DateTime.now();

    final List<ConnectivityResult> connectivityResult =
        await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
      throw CustomException('No internet connection');
    }
    final jwt = await LoginPostRequests.getAccessToken();

    final headers = {
      // 'medium': 'phone',
      'Content-Type': contenttype ?? 'text/plain',
      'Authorization': 'Bearer $jwt',
    };
    var request = http.Request('POST', Uri.parse(url));
    request.body = requestBody;
    request.headers.addAll(headers);

    if (kDebugMode) {
      print("url ${request.url}");
      print("body ${request.body}");
      print("header ${request.headers}");
    }

    try {
      http.StreamedResponse response =
          await request.send().timeout(timeout ?? const Duration(seconds: 5));

      DateTime later = DateTime.now();

      if (kDebugMode) {
        print("Time taken: ${later.difference(now).inMilliseconds} ms");
        print(response.statusCode);
      }

      if (response.statusCode == 200) {
        var resp = await response.stream.bytesToString();
        if (kDebugMode) {
          print(resp);
        }
        return resp;
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        await LoginPostRequests.deleteStoredData();
        mainNavigatorKey.currentState
            ?.pushNamedAndRemoveUntil('/login', (route) => false);
        throw CustomException(response.reasonPhrase ??
            'Redirecting to login page..Please login again');
      } else {
        String responseBody = await response.stream.bytesToString();
        if (kDebugMode) {
          print(responseBody);
        }
        throw CustomException(responseBody);
      }
    } on TimeoutException {
      throw CustomException('Request timed out');
    }
  }
}
