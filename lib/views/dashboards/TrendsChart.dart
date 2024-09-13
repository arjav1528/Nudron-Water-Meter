import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/rendering.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:water_metering/main.dart';
import 'package:water_metering/utils/no_entries.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/view_model/custom_exception.dart';

import '../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../model/chartModels.dart';
import '../../theme/theme2.dart';
import '../../utils/alert_message.dart';
import '../../utils/new_loader.dart';
import '../widgets/containers/CustomMultipleSelectorHorizontal.dart';
import '../widgets/containers/exportToExcel.dart';

List<Color> listOfBarColor = [
  const Color(0xffa31420),
  const Color(0xffe42030),
  const Color(0xffec646f),
];

var xLabelsMonthly = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec"
];

List<Color> listOfLineColor = [
  const Color(0xff45b4d9),
  const Color(0xff00bc8a),
  const Color(0xffe3b039),
];
double animationDuration = 200;

TooltipBehavior createCustomTooltipBehavior({
  required NudronChartMap? dataMap,
  int? indexMonth,
  required BuildContext context,
}) {
  return TooltipBehavior(
    color: Provider.of<ThemeNotifier>(context).currentTheme.dialogBG,
    tooltipPosition: TooltipPosition.pointer,
    activationMode: ActivationMode.singleTap,
    enable: true,
    shouldAlwaysShow: false,
    animationDuration: 100,
    // duration: 100,
    builder: (dynamic data, dynamic point, dynamic series, int pointIndex,
        int seriesIndex) {
      if (dataMap == null) return Container();

      List<String> tooltipContent = [];
      DateFormat monthFormatter = DateFormat('MMM');
      String x = data.x;
      int xNumeric;

      if (indexMonth != null) {
        xNumeric = int.parse(x); // Parse day as integer
      } else {
        // Convert month abbreviation to month number
        xNumeric = monthFormatter.parse(x.replaceAll('*', '')).month;
      }

      List<int> yearKeys = dataMap.getYearKeys();
      for (int year in yearKeys) {
        NudronChartData2? yearData;
        if (indexMonth != null) {
          yearData = dataMap.getDayDataChart(year, indexMonth, xNumeric);
        } else {
          yearData = dataMap.getMonthDataChart(year, xNumeric);
        }

        if (yearData != null) {
          tooltipContent
              .add("US '${year.toString().substring(2)}: ${yearData.usage}");
          tooltipContent
              .add("AL '${year.toString().substring(2)}: ${yearData.alerts}");
        }
      }

      tooltipContent.sort();

      if (tooltipContent.isEmpty)
        return Container(
          padding: const EdgeInsets.all(4.0),
          child: Text(
            "No data available",
            style: GoogleFonts.roboto(
              fontSize: ThemeNotifier.small.minSp,
              color: Provider.of<ThemeNotifier>(context)
                  .currentTheme
                  .basicAdvanceTextColor,
            ),
          ),
        );

      return Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (String content in tooltipContent)
              Text(content,
                  style: GoogleFonts.roboto(
                    fontSize: ThemeNotifier.small.minSp,
                    color: Provider.of<ThemeNotifier>(context)
                        .currentTheme
                        .basicAdvanceTextColor,
                  )),
          ],
        ),
      );
    },
  );
}

getLabelName(int year, bool isAlerts, bool isFullScreen) {
  if (isFullScreen) {
    if (isAlerts) {
      return "Alerts $year";
    } else {
      return "Usage $year";
    }
  } else {
    if (isAlerts) {
      return "AL '${year.toString().substring(2)}";
    } else {
      return "US '${year.toString().substring(2)}";
    }
  }
}

class MonthlyChart extends StatefulWidget {
  final Function(int month) onMonthSelected;
  final Function onSaveChart;
  final bool isFullScreen;

  const MonthlyChart(
      {Key? key,
      required this.onMonthSelected,
      required this.onSaveChart,
      required this.isFullScreen})
      : super(key: key);

  @override
  _MonthlyChartState createState() => _MonthlyChartState();
}

class _MonthlyChartState extends State<MonthlyChart> {
  List<CartesianSeries<Entries, String>> monthlySeries = [];
  double usageMaximum = 535.7;
  double alertMaximum = 144;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final dataMap = BlocProvider.of<DashboardBloc>(context).nudronChartData;
        if (dataMap != null) {
          _getSeriesMonthly(dataMap);
        }
      }
    });
  }

  void _getSeriesMonthly(NudronChartMap dataMap) {
    List<CartesianSeries<Entries, String>> series = [];
    String currentMonth = DateFormat('MM').format(DateTime.now());

    Map<int, List<Entries>> allEntries = {};
    int maxAlerts = 0;
    int maxUsages = 0;

    List<int> years = dataMap.getYearKeys();
    Set<int> doneMonths =
        {}; // To keep track of months that have data across all years

    // Collect data entries for all years without adding missing months
    for (int year in years) {
      List<Entries> monthlyEntries = [];

      for (int month = 1; month <= 12; month++) {
        var monthData = dataMap.getMonthDataChart(year, month);
        String monthLabel = NudronChartMap.getMonthName(month) +
            (month == int.parse(currentMonth) ? "*" : "");

        if (monthData != null) {
          // Add data if available
          monthlyEntries.add(Entries(
            alerts: monthData.alerts,
            usages: monthData.usage,
            x: monthLabel,
            x2: year.toString(),
          ));
          doneMonths.add(month); // Track months that have data
          maxAlerts =
              monthData.alerts > maxAlerts ? monthData.alerts : maxAlerts;
          maxUsages = monthData.usage > maxUsages ? monthData.usage : maxUsages;
        }
      }

      allEntries[year] = monthlyEntries;
    }

    // if (doneMonths.isNotEmpty) {
    //   int firstMonthWithData = doneMonths.reduce((a, b) => a < b ? a : b);
    //   int lastMonthWithData = doneMonths.reduce((a, b) => a > b ? a : b);
    //
    //   // Find all months between the first and last month with data
    //   Set<int> monthsToFill = Set.from(List.generate(
    //       lastMonthWithData - firstMonthWithData + 1,
    //       (index) => firstMonthWithData + index));
    //   Set<int> missingMonths = monthsToFill.difference(doneMonths);
    //
    //   // Add missing months to the first year in the list
    //   int firstYear = years.first;
    //   List<Entries>? firstYearEntries = allEntries[firstYear];
    //
    //   if (missingMonths.isNotEmpty && firstYearEntries != null) {
    //     for (int month in missingMonths) {
    //       String monthLabel = NudronChartMap.getMonthName(month) +
    //           (month == int.parse(currentMonth) ? "*" : "");
    //       // Add dummy entry for the missing month
    //       firstYearEntries.add(Entries(
    //         alerts: 0, // No data, so zero alerts
    //         usages: 0, // No data, so zero usage
    //         x: monthLabel,
    //         x2: firstYear.toString(),
    //       ));
    //     }
    //
    //     // Sort the entries by month index to ensure the correct order
    //     firstYearEntries.sort((a, b) {
    //       int monthA =
    //           dataMap.getMonthNumberFromName(a.x.replaceAll('*', '').trim());
    //       int monthB =
    //           dataMap.getMonthNumberFromName(b.x.replaceAll('*', '').trim());
    //       return monthA.compareTo(monthB);
    //     });
    //
    //     // Update the allEntries map with the sorted data
    //     allEntries[firstYear] = firstYearEntries;
    //   }
    // }

    alertMaximum = customRound(maxAlerts.toDouble() * 3);
    usageMaximum = customRound(maxUsages.toDouble() * 1.1);
    int colorIndex = 0;
    if (allEntries.isNotEmpty) {
      List<Entries> dummyEntries = [];
      for (int month = 1; month <= 12; month++) {
        String monthLabel = NudronChartMap.getMonthName(month) +
            (month == int.parse(currentMonth) ? "*" : "");
        dummyEntries.add(Entries(
          alerts: 0,
          usages: 0,
          x: monthLabel,
          x2: years.first.toString(),
        ));
      }

      series.add(LineSeries<Entries, String>(
        dataSource: dummyEntries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => 0,
        isVisibleInLegend: false,
        // visible: false,
        color: Colors.transparent,
        // Fully transparent color
        enableTooltip: false,
        name: '',
        // No label
        markerSettings: MarkerSettings(isVisible: false), // No marker
      ));
    }
    // Generate the series from the allEntries map
    allEntries.forEach((year, entries) {
      series.add(ColumnSeries<Entries, String>(
        animationDuration: animationDuration,
        onPointDoubleTap: (ChartPointDetails details) async {
          final selectedMonthLabel = details.dataPoints![details.pointIndex!].x;
          final monthName = selectedMonthLabel.replaceAll('*', '').trim();
          int selectedMonth = NudronChartMap.getMonthNumberFromName(monthName);
          widget.onMonthSelected(selectedMonth);
        },
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.alerts,
        name: getLabelName(year, true, widget.isFullScreen),
        yAxisName: 'alert',
        color: listOfBarColor[colorIndex % listOfBarColor.length],
      ));
      series.add(LineSeries<Entries, String>(
        animationDuration: animationDuration,
        markerSettings: MarkerSettings(
            color: listOfLineColor[colorIndex % listOfLineColor.length],
            isVisible: true),
        onPointDoubleTap: (ChartPointDetails details) async {
          final selectedMonthLabel = details.dataPoints![details.pointIndex!].x;
          final monthName = selectedMonthLabel.replaceAll('*', '').trim();
          print(
              "Selected month: $monthName, Selected month label: $selectedMonthLabel");
          int selectedMonth = NudronChartMap.getMonthNumberFromName(monthName);
          widget.onMonthSelected(selectedMonth);
        },
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.usages,
        yAxisName: 'waterUsage',
        name: getLabelName(year, false, widget.isFullScreen),
        color: listOfLineColor[colorIndex % listOfLineColor.length],
      ));
      colorIndex++;
    });

    setState(() {
      monthlySeries = series;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BasicChart(
      series: monthlySeries,
      onSaveChart: widget.onSaveChart,
      switchToDaily: widget.onMonthSelected,
      isFullScreen: widget.isFullScreen,
      usageMaximum: usageMaximum,
      alertMaximum: alertMaximum,
      tooltipBehavior: createCustomTooltipBehavior(
        dataMap: BlocProvider.of<DashboardBloc>(context).nudronChartData,
        indexMonth: null,
        context: context,
      ),

      middleWidget: Text(
        "MONTHLY TREND",
        style: GoogleFonts.robotoMono(
          fontSize: ThemeNotifier.small.minSp,
          color: Provider.of<ThemeNotifier>(context)
              .currentTheme
              .basicAdvanceTextColor,
          fontWeight: FontWeight.bold,
        ),
      ),
      // No specific month, for monthly view
      isDaily: false,
    );
  }
}

double customRound(double value) {
  int numDigits = value.abs().toInt().toString().length;
  if (numDigits == 1) {
    return 8;
  }

  if (numDigits == 2) {
    return ((value / 4).ceil()) * 4.toDouble();
  }

  // Calculate the base for rounding based on the number of digits
  int base = pow(10, numDigits - 1).toInt();

  // If numDigits is odd, multiply base by 5 (to handle cases like 500, 5000, etc.)
  if (numDigits % 2 == 0) {
    base = base ~/ 2.0;
  }

  // Round down to the nearest multiple of the calculated base
  var a = ((value / base).ceil() * base).toDouble();
  print("$value, $a");
  return a;
}

class DailyChart extends StatefulWidget {
  DailyChart({Key? key, required this.onSaveChart, required this.isFullScreen})
      : super(key: key);
  Function onSaveChart;
  bool isFullScreen;

  @override
  _DailyChartState createState() => _DailyChartState();
}

class _DailyChartState extends State<DailyChart> {
  List<CartesianSeries<Entries, String>> dailySeries = [];
  double usageMaximum = 535.7;
  double alertMaximum = 144;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _getSeriesDaily(NudronChartMap.selectedMonth.value);
      }
    });

    NudronChartMap.selectedMonth.addListener(() {
      if (mounted) {
        print(
            "Selected month changed to ${NudronChartMap.selectedMonth.value}");
        _getSeriesDaily(NudronChartMap.selectedMonth.value);
      }
    });
  }

  @override
  void dispose() {
    clearData(); // Clear the series when the widget is disposed
    super.dispose();
  }

  clearData() {
    dailySeries.clear();
    dailySeries =
        []; // This helps to ensure that the list is completely dereferenced
  }

  bool isShowingState = false;

  clearDailySeries() {
    clearData();
    setState(() {});
  }

  // @override
  // void dispose() {
  //   Provider.of<MonthNotifier>(context, listen: false)
  //       .removeListener(_handleMonthChange);
  //   super.dispose();
  // }

  // void _handleMonthChange(int month) {
  //   if (month != -1)
  //     _getSeriesDaily(month);
  //   else
  //     clearDailySeries();
  // }

  void _getSeriesDaily(int indexMonth) async {
    if (indexMonth == -1) {
      isShowingState = false;
      clearDailySeries();
      return;
    }

    final dataMap = BlocProvider.of<DashboardBloc>(context).nudronChartData;
    if (dataMap == null) return;

    List<CartesianSeries<Entries, String>> series = [];
    Map<int, List<Entries>> allEntries = {}; // Keyed by year

    int maxAlerts = 0;
    int maxUsages = 0;

    int maxDays = DateTime(2024, indexMonth + 1, 0).day;

    for (int year in dataMap.getYearKeys()) {
      List<Entries> yearEntries = [];
      for (int day = 1; day <= DateTime(year, indexMonth + 1, 0).day; day++) {
        NudronChartData2? dayData =
            dataMap.getDayDataChart(year, indexMonth, day);
        if (dayData != null) {
          yearEntries.add(Entries(
            alerts: dayData.alerts,
            usages: dayData.usage,
            x: day.toString(),
            x2: year.toString(),
          ));
          // Update maximum values
          maxAlerts = dayData.alerts > maxAlerts ? dayData.alerts : maxAlerts;
          maxUsages = dayData.usage > maxUsages ? dayData.usage : maxUsages;
        }
      }

      if (yearEntries.isNotEmpty) {
        allEntries[year] = yearEntries;
      }
    }

    alertMaximum = customRound(maxAlerts.toDouble() * 3);
    usageMaximum = customRound(maxUsages.toDouble() * 1.1);

    if (allEntries.isNotEmpty) {
      List<Entries> dummyEntries = [];
      for (int day = 1; day <= maxDays; day++) {
        dummyEntries.add(Entries(
          alerts: 0,
          usages: 0,
          x: day.toString(),
          x2: '',
        ));
      }

      series.add(LineSeries<Entries, String>(
        dataSource: dummyEntries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => 0,
        isVisibleInLegend: false,
        // Transparent at 0
        color: Colors.transparent,
        // Fully transparent color
        enableTooltip: false,
        name: '',
        // No label
        markerSettings: MarkerSettings(isVisible: false), // No marker
      ));
    }

    // Generate the series for each year
    int seriesIndex = 0;
    allEntries.forEach((year, entries) {
      // Column series for alerts
      series.add(ColumnSeries<Entries, String>(
        animationDuration: animationDuration,
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.alerts,
        color: listOfBarColor[seriesIndex % listOfBarColor.length],
        yAxisName: 'alert',
        name: getLabelName(year, true, widget.isFullScreen),
      ));

      // Line series for usages
      series.add(LineSeries<Entries, String>(
        animationDuration: animationDuration,
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.usages,
        markerSettings: MarkerSettings(
          color: listOfLineColor[seriesIndex % listOfLineColor.length],
          isVisible: true,
        ),
        color: listOfLineColor[seriesIndex % listOfLineColor.length],
        yAxisName: 'waterUsage',
        name: getLabelName(year, false, widget.isFullScreen),
      ));
      seriesIndex++;
    });

    // Add a transparent series to ensure all days are shown

    setState(() {
      isShowingState = true;
      dailySeries = series;
    });
  }

  void switchBackToMonthly() {
    NudronChartMap.selectedMonth.value = -1;
  }

  @override
  Widget build(BuildContext context) {
    return !isShowingState
        ? Container()
        : BasicChart(
            key: UniqueKey(),
            isFullScreen: widget.isFullScreen,
            onSaveChart: widget.onSaveChart,
            middleWidget: Builder(
              builder: (context) {
                return Row(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        splashColor: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .splashColor,
                        splashFactory: InkRipple.splashFactory,
                        radius: 20.minSp,
                        child: Container(
                          height: 41.minSp,
                          width: 41.minSp,
                          child: Icon(
                            Icons.arrow_back_sharp,
                            size: 30.minSp,
                            color: Provider.of<ThemeNotifier>(context)
                                .currentTheme
                                .basicAdvanceTextColor
                                .withOpacity(0.8),
                          ),
                        ),
                        onTap: () async {
                          switchBackToMonthly();
                        },
                      ),
                    ),
                    Text(
                      "${xLabelsMonthly[NudronChartMap.selectedMonth.value - 1]} Trend"
                          .toUpperCase(),
                      style: GoogleFonts.robotoMono(
                        fontSize: ThemeNotifier.small.minSp,
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .basicAdvanceTextColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
            series: dailySeries,
            usageMaximum: usageMaximum,
            alertMaximum: alertMaximum,
            tooltipBehavior: createCustomTooltipBehavior(
              dataMap: BlocProvider.of<DashboardBloc>(context).nudronChartData,
              indexMonth: NudronChartMap.selectedMonth.value,
              context: context,
            ),
            isDaily: true,
          );
  }
}

class TrendsChart extends StatefulWidget {
  final bool isFullScreen;

  TrendsChart({super.key, this.isFullScreen = false});

  @override
  _TrendsChartState createState() => _TrendsChartState();
}

class _TrendsChartState extends State<TrendsChart> {
  // final GlobalKey chartKey = GlobalKey();

  GlobalKey repaintBoundaryKey = GlobalKey(); // Define a global key

  Future<void> _saveChartAsImage(BuildContext context) async {
    try {
      // Show the loader while we perform background operations
      await LoaderUtility.showLoader(
        context,
        _performScreenshotCapture(context),
      ).then((filePath) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Chart saved to $filePath')),
        );

        // Open the saved image file
        OpenFile.open(filePath, linuxByProcess: true);
      }).catchError((e) {
        CustomAlert.showCustomScaffoldMessenger(
          mainNavigatorKey.currentContext!,
          "Error in saving chart $e",
          AlertType.error,
        );
      });
    } catch (e) {
      print("Error during screenshot capture: $e");
    }
  }

  Future<String?> _performScreenshotCapture(BuildContext context) async {
    try {
      // Push the fullscreen chart without awaiting the pop
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context2) => BlocProvider.value(
            value: BlocProvider.of<DashboardBloc>(context),
            child: RepaintBoundary(
              key: repaintBoundaryKey,
              child: Scaffold(
                backgroundColor:
                    Provider.of<ThemeNotifier>(context).currentTheme.bgColor,
                body: RotatedBox(
                  quarterTurns: 1, // Rotate 90 degrees
                  child: Column(
                    children: [
                      CustomMultipleSelectorHorizontal2(),
                      Container(
                        height: 3.minSp, // Divider
                        color: CommonColors.yellow,
                      ),
                      Expanded(
                        child: NudronChartMap.selectedMonth.value == -1
                            ? MonthlyChart(
                                onMonthSelected: (a) {},
                                isFullScreen: true,
                                onSaveChart: () {})
                            : DailyChart(
                                onSaveChart: () {}, isFullScreen: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Wait for the widget to render completely
      Completer<void> completer = Completer<void>();
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // Ensure the repaint boundary is done painting
        RenderRepaintBoundary boundary = repaintBoundaryKey.currentContext!
            .findRenderObject() as RenderRepaintBoundary;

        while (boundary.debugNeedsPaint) {
          await Future.delayed(Duration(
              milliseconds: 300)); // Keep waiting until it's done painting
        }
        completer.complete();
      });

      await completer.future;

      // Add custom delay to ensure rendering is complete
      // await Future.delayed(
      //     Duration(milliseconds: 300)); // Custom delay to ensure completeness

      // Now take the screenshot
      RenderRepaintBoundary boundary = repaintBoundaryKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3);
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Pop the fullscreen chart after the screenshot is captured
      Navigator.pop(context);
      await Permission.storage.request();
      // Save the image file in the external storage directory
      Directory? directory = await getExternalStorageDirectory();
      String filePath = "${directory?.path}/chart.png";

      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(pngBytes);

      return filePath;
    } catch (e) {
      throw CustomException("Error in saving chart: $e");
    }
  }

  void switchToDaily(int month) {
    print("Switching to daily chart for month $month");
    NudronChartMap.selectedMonth.value = month;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                MonthlyChart(
                    onMonthSelected: switchToDaily,
                    isFullScreen: widget.isFullScreen,
                    onSaveChart: _saveChartAsImage),
                DailyChart(
                    onSaveChart: _saveChartAsImage,
                    isFullScreen: widget.isFullScreen),
              ],
            );
          },
        ),
      ],
    );
  }
}

class BasicChart extends StatelessWidget {
  final List<CartesianSeries<Entries, String>> series;
  final double usageMaximum;
  final double alertMaximum;
  final bool isDaily;
  final TooltipBehavior tooltipBehavior;
  final Widget middleWidget;
  final Function onSaveChart;
  final bool isFullScreen;
  final Function? switchToDaily;

  BasicChart({
    Key? key,
    required this.onSaveChart,
    required this.series,
    required this.usageMaximum,
    required this.alertMaximum,
    required this.tooltipBehavior,
    this.isDaily = false,
    required this.middleWidget,
    required this.isFullScreen,
    this.switchToDaily,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: LayoutBuilder(builder: (context, constriants) {
        return series.isEmpty && !isDaily
            ? NoEntries()
            : Container(
                color: Provider.of<ThemeNotifier>(context).currentTheme.bgColor,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                child: Column(
                  children: [
                    Container(
                      // color:Colors.green,
                      // height: 25.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "USAGE(L)",
                            style: GoogleFonts.robotoMono(
                              fontSize: ThemeNotifier.small.minSp,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .basicAdvanceTextColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              middleWidget,
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  splashColor:
                                      Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .splashColor,
                                  splashFactory: InkRipple.splashFactory,
                                  radius: 20.minSp,
                                  child: Container(
                                    height: 41.minSp,
                                    width: 41.minSp,
                                    child: Icon(
                                      Icons.save,
                                      size: 30.minSp,
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .basicAdvanceTextColor
                                          .withOpacity(0.8),
                                    ),
                                  ),
                                  onTap: () async {
                                    bool confirm = await showDialog(
                                      context: context,
                                      builder: (context2) {
                                        return ConfirmationDialog(
                                          heading: "Export image",
                                          message:
                                              "Do you want to save this chart as an image?"
                                                  .toUpperCase(),
                                        );
                                      },
                                    );

                                    if (confirm == true) {
                                      onSaveChart(context);
                                    }
                                  },
                                ),
                              ),
                              if (!isFullScreen)
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    splashColor:
                                        Provider.of<ThemeNotifier>(context)
                                            .currentTheme
                                            .splashColor,
                                    splashFactory: InkRipple.splashFactory,
                                    radius: 20.minSp,
                                    child: Container(
                                      height: 41.minSp,
                                      width: 41.minSp,
                                      child: Icon(
                                        Icons.zoom_out_map,
                                        size: 30.minSp,
                                        color:
                                            Provider.of<ThemeNotifier>(context)
                                                .currentTheme
                                                .basicAdvanceTextColor
                                                .withOpacity(0.8),
                                      ),
                                    ),
                                    onTap: () async {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context2) =>
                                              BlocProvider.value(
                                            value:
                                                BlocProvider.of<DashboardBloc>(
                                                    context),
                                            child: Scaffold(
                                              backgroundColor:
                                                  Provider.of<ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .bgColor,
                                              appBar: AppBar(
                                                backgroundColor:
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .bgColor,
                                                leading: IconButton(
                                                  icon: Icon(
                                                    Icons.arrow_back,
                                                    color: Provider.of<
                                                                ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .basicAdvanceTextColor,
                                                  ),
                                                  onPressed: () {
                                                    Navigator.pop(context2);
                                                  },
                                                ),
                                                title: Text('Fullscreen Chart',
                                                    style: TextStyle(
                                                        color: Provider.of<
                                                                    ThemeNotifier>(
                                                                context)
                                                            .currentTheme
                                                            .basicAdvanceTextColor)),
                                              ),
                                              body: Center(
                                                child: RotatedBox(
                                                  quarterTurns: 1,
                                                  // Rotate 90 degrees
                                                  child: TrendsChart(
                                                      isFullScreen: true),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            "ALERTS",
                            style: GoogleFonts.robotoMono(
                              fontSize: ThemeNotifier.small.minSp,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .basicAdvanceTextColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // width: isFullScreen
                    //     ? constriants.maxWidth
                    //     : constriants.maxWidth * 1.5,
                    Expanded(
                      // height: constriants.maxHeight -25,
                      child: isDaily && series.length == 0
                          ? NoEntries()
                          : SfCartesianChart(
                              onAxisLabelTapped: (args) {
                                // var a=DateTime.now();
                                if (args.axisName == 'primaryXAxis') {
                                  if (!isDaily && switchToDaily != null) {
                                    final monthName =
                                        args.text.replaceAll('*', '').trim();
                                    int selectedMonth =
                                        NudronChartMap.getMonthNumberFromName(
                                            monthName);
                                    switchToDaily!(selectedMonth);
                                  }
                                }
                                // var b=DateTime.now();
                                // print(b.difference(a).inMicroseconds);
                              },
                              plotAreaBorderWidth: 0,
                              margin: const EdgeInsets.only(top: 0),
                              legend: Legend(
                                isVisible: true,
                                textStyle: GoogleFonts.roboto(
                                  fontSize: ThemeNotifier.small.minSp,
                                  color: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                                ),
                                position: LegendPosition.bottom,
                                itemPadding: 10.w,
                                orientation: LegendItemOrientation.horizontal,
                                overflowMode: LegendItemOverflowMode.wrap,
                              ),
                              zoomPanBehavior: ZoomPanBehavior(
                                enablePanning: true,
                                enablePinching: true,
                                zoomMode: ZoomMode.x,
                                enableMouseWheelZooming: true,
                                enableDoubleTapZooming: false,
                                enableSelectionZooming: false,
                              ),
                              primaryXAxis: CategoryAxis(
                                // plotOffset: 10,

                                // placeLabelsNearAxisLine: true,
                                initialVisibleMinimum:
                                    isFullScreen ? null : -0.5,
                                // labelAlignment: LabelAlignment.start,
                                initialVisibleMaximum: isFullScreen
                                    ? null
                                    : isDaily
                                        ? 14
                                        : 6,
                                axisLine: AxisLine(
                                    width: 1,
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .gridLineColor),
                                labelStyle: GoogleFonts.roboto(
                                  fontSize: ThemeNotifier.small.minSp,
                                  color: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                                ),
                                desiredIntervals: isFullScreen
                                    ? null
                                    : isDaily
                                        ? 14
                                        : 6,
                                labelPlacement: LabelPlacement.betweenTicks,
                                majorGridLines: MajorGridLines(
                                    width: 0.w,
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .gridLineColor),
                                // minimum: 0,
                                // maximum: isDaily
                                //     ? DateTime(
                                //                 2020,
                                //                 NudronChartMap
                                //                         .selectedMonth.value +
                                //                     1,
                                //                 0)
                                //             .day
                                //             .toDouble() -
                                //         1
                                //     : 11,
                                // Adjusted for daily or monthly
                                interval: 1,
                              ),
                              primaryYAxis: NumericAxis(
                                axisLine: AxisLine(
                                    width: 0,
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .gridLineColor),
                                numberFormat: NumberFormat.compact(),
                                desiredIntervals: 4,

                                majorGridLines: MajorGridLines(
                                    width: 0.5.w,
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .gridLineColor),
                                labelStyle: GoogleFonts.roboto(
                                  fontSize: ThemeNotifier.small.minSp,
                                  color: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                                ),
                                opposedPosition: false,
                                name: 'waterUsage',
                                minimum: 0,
                                // maximumLabels: 3,
                                maximum: usageMaximum,
                                title: AxisTitle(
                                  text: '',
                                  textStyle: TextStyle(
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .basicAdvanceTextColor,
                                    fontFamily: 'Roboto',
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              axes: <ChartAxis>[
                                NumericAxis(
                                  axisLine: AxisLine(
                                      width: 0,
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .gridLineColor),
                                  numberFormat: NumberFormat.compact(),
                                  opposedPosition: true,
                                  desiredIntervals: 4,
                                  // labelAlignment: LabelAlignment.end,
                                  name: 'alert',
                                  autoScrollingMode: AutoScrollingMode.start,
                                  minimum: 0,
                                  maximum: alertMaximum,
                                  // maximumLabels: 3,
                                  majorGridLines: MajorGridLines(
                                      width: 0.w,
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .gridLineColor),
                                  labelStyle: GoogleFonts.roboto(
                                    fontSize: ThemeNotifier.small.minSp,
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .basicAdvanceTextColor,
                                  ),
                                  title: AxisTitle(
                                    text: '',
                                    textStyle: TextStyle(
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .basicAdvanceTextColor,
                                      fontFamily: 'Roboto',
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                              tooltipBehavior: tooltipBehavior,
                              series: series,
                            ),
                    ),
                  ],
                ),
              );
      }),
    );
  }
}
