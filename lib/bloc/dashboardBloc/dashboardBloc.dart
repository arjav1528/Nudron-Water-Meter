import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:water_metering/main.dart';
import 'package:water_metering/utils/alert_message.dart';
import 'package:water_metering/utils/excel_helpers.dart';
import 'package:water_metering/view_model/custom_exception.dart';
import 'package:water_metering/view_model/data_post_requests.dart';

import '../../model/chartModels.dart';
import '../../model/filterAndSummaryForProject.dart';
import '../../model/userInfo.dart';

import '../../view_model/loginPostRequests.dart';
import 'dashboardEvent.dart';
import 'dashboardState.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  UserInfo userInfo = const UserInfo(
    id: "1234",
    name: "Fake name",
    email: "fakeemail@gmail.com",
    emailVerified: false,
    phone: "+919999999999",
    phoneVerified: false,
  );

  List<String> projects = [];
  FilterAndSummaryForProject? filterData;
  var summaryData;
  NudronChartMap? nudronChartData;
  int screenIndex = 0;
  GlobalKey repaintBoundaryKey = GlobalKey(); // Define a global key
  changeKey(GlobalKey key) {
    print("Key changed");
    repaintBoundaryKey = key;
  }

  Future<void> captureSS() async {
    try {
      if (screenIndex == 0) {
        screenIndex = 1;
        emit(ChangeScreen());
        await Future.delayed(Duration(milliseconds: 10));
        screenIndex = 0;
        emit(ChangeScreen());
      }
      await Future.delayed(Duration(milliseconds: 100));
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        RenderRepaintBoundary boundary = repaintBoundaryKey.currentContext!
            .findRenderObject() as RenderRepaintBoundary;

        // Retry mechanism: Check if boundary needs paint
        while (boundary.debugNeedsPaint) {
          // Wait for a bit and retry
          await Future.delayed(Duration(milliseconds: 200));
          boundary = repaintBoundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
        }

        // If it still needs paint, show an error message
        if (boundary.debugNeedsPaint) {
          CustomAlert.showCustomScaffoldMessenger(
              mainNavigatorKey.currentContext!,
              "Error in capturing screenshot: Boundary is not ready to paint",
              AlertType.error);
          return;
        }

        ui.Image image = await boundary.toImage(pixelRatio: 3);
        ByteData? byteData =
            await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          CustomAlert.showCustomScaffoldMessenger(
              mainNavigatorKey.currentContext!,
              "Error in capturing screenshot: ByteData is null",
              AlertType.error);
          return;
        }

        Uint8List pngBytes = byteData.buffer.asUint8List();
        await Permission.storage.request();

        Directory? directory = await getExternalStorageDirectory();
        if (directory == null) {
          CustomAlert.showCustomScaffoldMessenger(
              mainNavigatorKey.currentContext!,
              "Error: External storage directory not available",
              AlertType.error);
          return;
        }

        String filePath = "${directory.path}/chart.png";
        File file = File(filePath);
        await file.create(recursive: true);
        await file.writeAsBytes(pngBytes);

        OpenFile.open(filePath, linuxByProcess: true);
      });
    } catch (e) {
      CustomAlert.showCustomScaffoldMessenger(mainNavigatorKey.currentContext!,
          "Error in capturing screenshot: ${e.toString()}", AlertType.error);
    }
  }

  changeScreen() {
    screenIndex = 1 - screenIndex;
    emit(ChangeScreen());
  }

  int selectedMonth = getCurrentMonth() - 1;

  List<String> currentFilters = [];

  refreshSummaryPage() {
    if (state is RefreshSummaryPage) {
      emit(RefreshSummaryPage2());
    } else {
      emit(RefreshSummaryPage());
    }
  }

  selectMonth(int month) async {
    String? project = currentFilters.firstOrNull;
    if (project == null) {
      throw CustomException(
          "Please select a project in the TRENDS page first.");
    }

    summaryData = await DataPostRequests.getBillingData(
        project: project, monthNumber: month);
    selectedMonth = month;
    refreshSummaryPage();
  }

  setBillingFormula(String formula) async {
    String? project = currentFilters.firstOrNull;
    if (project == null) {
      throw CustomException(
          "Please select a project in the TRENDS page first.");
    }

    await DataPostRequests.setBillingFormula(
        project: project, formulaString: formula);
    if (filterData != null) {
      filterData!.summaryFormattedtext = formula;
    }
    refreshSummaryPage();
  }

  static getCurrentMonth() {
    DateTime currentDate = DateTime.now();
    return (currentDate.year - 2020) * 12 + currentDate.month;
  }

  List<String> getMonthNumbers() {
    int currentMonthNumber =
        getCurrentMonth(); // (currentDate.year - startDate.year) * 12 + currentDate.month;

    // Generate the last 12 months
    List<int> months = [];
    for (int i = 1; i < 13; i++) {
      months.add(currentMonthNumber - i);
    }
    return months.map((e) => e.toString()).toList();
  }

  String convertMonthNumberToText(String monthNumber) {
    // Try to parse the string to an integer
    int? monthNum = int.tryParse(monthNumber);

    // If parsing fails, return the original text
    if (monthNum == null) {
      return monthNumber;
    }

    // Calculate the year and month based on the parsed month number
    int year = 2020 + (monthNum - 1) ~/ 12;
    int month = (monthNum - 1) % 12 + 1;

    // Define month names
    List<String> monthNames = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];

    // Convert to "Month-Year" format
    return "${monthNames[month - 1]} $year";
  }

  getFiltersAndSummaryForProject(String project) async {
    return FilterAndSummaryForProject(
        data: await DataPostRequests.getFilters(project: project));
  }

  exportDataToExcel(var data, bool exportToIncludeWholeData) async {
    // try {
    //   await DataPostRequests.exportDataToExcel(
    //       data: trendsData, fileName: "TrendsData");
    // } catch (e) {
    //   CustomAlert.showCustomScaffoldMessenger(mainNavigatorKey.currentContext!,
    //       "Error in exporting data : ${e.toString()}", AlertType.error);
    // }
    CustomAlert.showCustomScaffoldMessenger(mainNavigatorKey.currentContext!,
        "Preparing data for export...", AlertType.info);
    String? path;
    if (exportToIncludeWholeData) {
      path = await ExcelHelper.exportToExcel([
        ["Selected Data", data],
        ["Trends Data", nudronChartData?.getWholeData()]
      ]);
    } else {
      path = await ExcelHelper.exportToExcel([
        ["Selected Data", data]
      ]);
    }

    if (path != null) {
      CustomAlert.showCustomScaffoldMessenger(mainNavigatorKey.currentContext!,
          "Data exported successfully to $path", AlertType.success);
    }
  }

  updateSelectedFilters(
      List<String?> filters, FilterAndSummaryForProject? filterData) async {
    bool toRefreshSummaryPage = false;
    if (currentFilters.firstOrNull != filters.firstOrNull) {
      toRefreshSummaryPage = true;
    }

    currentFilters.clear();
    for (var filter in filters) {
      if (filter != null) {
        currentFilters.add(filter);
      }
    }
    this.filterData = filterData;
    await loadTrendsData(currentFilters.firstOrNull);
    //TODO: Check if this is needed
    try {
      await loadTrendsData(currentFilters.firstOrNull);
    } catch (e) {
      CustomAlert.showCustomScaffoldMessenger(mainNavigatorKey.currentContext!,
          "Error in loading trends data : ${e.toString()}", AlertType.error);
      return;
    }

    try {
      if (toRefreshSummaryPage) {
        await selectMonth(selectedMonth);
      }
    } catch (e) {
      CustomAlert.showCustomScaffoldMessenger(mainNavigatorKey.currentContext!,
          "Error in loading summary data : ${e.toString()}", AlertType.error);
      return;
    }
    refreshDashboard();
  }

  getDateFromDayNumber(int dayNumber) {
    // var date = DateTime.now().subtract(Duration(days: dayNumber));
    // return "${date.year}-${date.month}-${date.day}";
    //day number is day from 1/1/2020
    var date = DateTime.utc(2020, 1, 1).add(Duration(days: dayNumber));
    //DATE FORMAT: 01-01-2020
    return DateFormat('dd-MMM-yy').format(date);
  }

  updateTrendsData(var newData) {
    // nudronChartData = NudronChartMap((newData[1] == null ||
    //         (newData[1].runtimeType is String && newData[1] == "null") ||
    //         (newData[1].runtimeType is List && newData[1].isEmpty))
    //     ? []
    //     : trendsData[1]
    //         .map<List<dynamic>>((item) => [item[0], item[1].toInt(), item[2]])
    //         .toList());

    nudronChartData = NudronChartMap(newData);
  }

  loadTrendsData(String? project) async {
    if (project == null) {
      return;
    }

    updateTrendsData(await DataPostRequests.getChartData(
        project: project,
        selectedLevels:
            currentFilters.length > 1 ? currentFilters.sublist(1) : [""]));
  }

  selectProject(int selectedIndex) async {
    if (selectedIndex < projects.length && selectedIndex >= 0) {
      if (projects[selectedIndex] == currentFilters.firstOrNull) {
        return null;
      }
      return await getFiltersAndSummaryForProject(projects[selectedIndex]);
    }
    return null;
  }

  checkAndAddProject(String projectName) {
    if (projectName.endsWith("Water Metering")) {
      projects.add(projectName.substring(0, projectName.length - 15));
    }
  }

  initUserInfo() async {
    print("Init called");
    try {
      Map<dynamic, dynamic> json = await LoginPostRequests.tokenCheck();
      this.projects.clear();
      var projects = json["projects"];
      for (var project in projects) {
        if (project["project"] != null) {
          checkAndAddProject(project["project"]);
        }
      }
      userInfo = UserInfo.fromJson(json["profile"]);
      String mfa = json["profile"]["multiFactor"] ?? '0';
      await LoginPostRequests.twoFAToggleVal(mfa == 'app' || mfa == 'sms');
    } catch (e) {
      throw ("Error in getting user info $e");
    }
  }

  updateProfile() async {
    await initUserInfo();
    emit(UserInfoUpdate());
  }

  switchBottomNavPos(int index) {
    if (bottomNavPos == index) {
      return;
    }
    bottomNavPos = index;
    emit(ChangeDashBoardNav());
  }

  int bottomNavPos = 0;

  refreshDashboard() {
    if (state is RefreshDashboard) {
      emit(RefreshDashboard2());
    } else {
      emit(RefreshDashboard());
    }
  }

  loadInitialData() async {
    try {
      await initUserInfo();
      LoginPostRequests.refreshListeners();
      emit(DashboardPageLoaded());
    } catch (e) {
      if (kDebugMode) {
        print("Error in loading initial data");

        print(e);
      }
      emit(DashboardPageError(message: e.toString()));
    }
  }

  DashboardBloc() : super(DashboardPageInitial()) {
    loadInitialData();
  }
}
