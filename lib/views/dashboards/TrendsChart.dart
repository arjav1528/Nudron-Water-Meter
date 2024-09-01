import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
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
import 'package:provider/provider.dart';

import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:water_metering/utils/no_entries.dart';
import 'package:water_metering/utils/pok.dart';

import '../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../model/chartModels.dart';
import '../../theme/theme2.dart';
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

ValueNotifier<int> selectedMonth = ValueNotifier(-1);

List<Color> listOfLineColor = [
  const Color(0xff45b4d9),
  const Color(0xffe3b039),
  const Color(0xff00bc8a),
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
          yearData = dataMap.getDayData(year, indexMonth, xNumeric);
        } else {
          yearData = dataMap.getMonthData(year, xNumeric);
        }

        if (yearData != null) {
          tooltipContent.add("Usage $year: ${yearData.usage}");
          tooltipContent.add("Alerts $year: ${yearData.alerts}");
        }
      }

      tooltipContent.sort();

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
      return "Al' ${year.toString().substring(2)}";
    } else {
      return "Us' ${year.toString().substring(2)}";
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
    for (int year in years) {
      List<Entries> monthlyEntries = [];
      for (int month = 1; month <= 12; month++) {
        var monthData = dataMap.getMonthData(year, month);
        String monthLabel = dataMap.getMonthName(month) +
            (month == int.parse(currentMonth) ? "*" : "");
        monthlyEntries.add(Entries(
          alerts: monthData.alerts,
          usages: monthData.usage,
          x: monthLabel,
          x2: year.toString(),
        ));
        maxAlerts = monthData.alerts > maxAlerts ? monthData.alerts : maxAlerts;
        maxUsages = monthData.usage > maxUsages ? monthData.usage : maxUsages;
      }
      allEntries[year] = monthlyEntries;
    }

    alertMaximum = maxAlerts.toDouble() * 3;
    usageMaximum = maxUsages.toDouble() * 1.1;

    int colorIndex = 0;
    allEntries.forEach((year, entries) {
      series.add(ColumnSeries<Entries, String>(
        animationDuration: animationDuration,
        onPointDoubleTap: (ChartPointDetails details) async {
          print("Month selected: ${details.pointIndex! + 1}");
          widget.onMonthSelected(details.pointIndex! + 1);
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
        onPointDoubleTap: (ChartPointDetails details) {
          widget.onMonthSelected(details.pointIndex! + 1);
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
        _getSeriesDaily(selectedMonth.value);
      }
    });

    selectedMonth.addListener(() {
      if (mounted) {
        _getSeriesDaily(selectedMonth.value);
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

    dataMap.printClass();

    List<CartesianSeries<Entries, String>> series = [];
    Map<int, List<Entries>> allEntries = {}; // Keyed by year

    int maxAlerts = 0;
    int maxUsages = 0;

    for (int year in dataMap.getYearKeys()) {
      List<Entries> yearEntries = [];
      for (int day = 1; day <= DateTime(year, indexMonth + 1, 0).day; day++) {
        NudronChartData2? dayData = dataMap.getDayData(year, indexMonth, day);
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
    alertMaximum = maxAlerts.toDouble() * 3;
    usageMaximum = maxUsages.toDouble() * 1.1;

    // Generating series for each year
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
        color: listOfLineColor[seriesIndex % listOfLineColor.length],
        yAxisName: 'waterUsage',
        name: getLabelName(year, false, widget.isFullScreen),
      ));
      seriesIndex++;
    });

    setState(() {
      isShowingState = true;

      dailySeries = series;
    });
  }

  void switchBackToMonthly() {
    selectedMonth.value = -1;
  }

  @override
  Widget build(BuildContext context) {
    return !isShowingState
        ? Container()
        : dailySeries.isEmpty
            ? NoEntries() // Placeholder before data is loaded
            : BasicChart(
                key: UniqueKey(),
                isFullScreen: widget.isFullScreen,
                onSaveChart: widget.onSaveChart,
                middleWidget: Builder(
                  builder: (context) {
                    final themeNotifier = Provider.of<ThemeNotifier>(context);
                    return Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 5.w),
                          child: GestureDetector(
                            onTap: () async {
                              switchBackToMonthly();
                            },
                            child: Icon(
                              Icons.arrow_back_sharp,
                              color: themeNotifier
                                  .currentTheme.basicAdvanceTextColor,
                              size: 18.minSp,
                            ),
                          ),
                        ),
                        Text(
                          "${xLabelsMonthly[selectedMonth.value - 1]} Trend",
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
                  dataMap:
                      BlocProvider.of<DashboardBloc>(context).nudronChartData,
                  indexMonth: selectedMonth.value,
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
  final GlobalKey chartKey = GlobalKey();

  Future<void> _saveChartAsImage() async {
    try {
      RenderRepaintBoundary boundary =
          chartKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage();
      ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // Get the external storage directory
      Directory? directory = await getExternalStorageDirectory();
      String filePath = "${directory?.path}/chart.png";

      // Save the image file in the external storage directory
      File imgFile = File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(pngBytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Chart saved to $filePath')),
      );

      // Open the saved image file
      await OpenFile.open(imgFile.path, linuxByProcess: true);
    } catch (e) {
      print(e);
    }
  }

  void showCustomDialog(
      BuildContext context, double width, double height, Widget content) {
    print("Showing dialog");
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          insetPadding: EdgeInsets.zero,
          // Removes the default padding around the dialog
          child: SizedBox(
            width: width,
            height: height,
            child: content,
          ),
        );
      },
    );
  }

  void switchToDaily(int month) {
    print("Switching to daily chart for month $month");
    selectedMonth.value = month;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RepaintBoundary(
          key: chartKey,
          child: LayoutBuilder(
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
        ),
        // Positioned(
        //   bottom: 0.h,
        //   left: 0.w,
        //   child: Row(
        //     children: [
        //       InkWell(
        //         splashColor: Provider.of<ThemeNotifier>(context)
        //             .currentTheme
        //             .splashColor,
        //         splashFactory: InkRipple.splashFactory,
        //         radius: 20.minSp,
        //         child: Container(
        //           height: 41.minSp,
        //           width: 41.minSp,
        //           child: Icon(
        //             Icons.save,
        //             size: 30.minSp,
        //             color: Provider.of<ThemeNotifier>(context)
        //                 .currentTheme
        //                 .basicAdvanceTextColor
        //                 .withOpacity(0.8),
        //           ),
        //         ),
        //         onTap: () async {
        //           bool confirm = await showDialog(
        //             context: context,
        //             builder: (context2) {
        //               return ConfirmationDialog(
        //                 heading: "Export image",
        //                 message: "Do you want to save this chart as an image?"
        //                     .toUpperCase(),
        //               );
        //             },
        //           );
        //
        //           if (confirm == true) {
        //             _saveChartAsImage();
        //           }
        //         },
        //       ),
        //       if (!widget.isFullScreen)
        //         InkWell(
        //           splashColor: Provider.of<ThemeNotifier>(context)
        //               .currentTheme
        //               .splashColor,
        //           splashFactory: InkRipple.splashFactory,
        //           radius: 20.minSp,
        //           child: Container(
        //             height: 41.minSp,
        //             width: 41.minSp,
        //             child: Icon(
        //               Icons.zoom_out_map,
        //               size: 30.minSp,
        //               color: Provider.of<ThemeNotifier>(context)
        //                   .currentTheme
        //                   .basicAdvanceTextColor
        //                   .withOpacity(0.8),
        //             ),
        //           ),
        //           onTap: () async {
        //             Navigator.push(
        //               context,
        //               MaterialPageRoute(
        //                 builder: (context2) => BlocProvider.value(
        //                   value: BlocProvider.of<DashboardBloc>(context),
        //                   child: Scaffold(
        //                     backgroundColor: Provider.of<ThemeNotifier>(context)
        //                         .currentTheme
        //                         .bgColor,
        //                     appBar: AppBar(
        //                       backgroundColor:
        //                           Provider.of<ThemeNotifier>(context)
        //                               .currentTheme
        //                               .bgColor,
        //                       leading: IconButton(
        //                         icon: Icon(
        //                           Icons.arrow_back,
        //                           color: Provider.of<ThemeNotifier>(context)
        //                               .currentTheme
        //                               .basicAdvanceTextColor,
        //                         ),
        //                         onPressed: () {
        //                           Navigator.pop(context2);
        //                         },
        //                       ),
        //                       title: Text('Fullscreen Chart',
        //                           style: TextStyle(
        //                               color: Provider.of<ThemeNotifier>(context)
        //                                   .currentTheme
        //                                   .basicAdvanceTextColor)),
        //                     ),
        //                     body: Center(
        //                       child: RotatedBox(
        //                         quarterTurns: 1, // Rotate 90 degrees
        //                         child: TrendsChart(isFullScreen: true),
        //                       ),
        //                     ),
        //                   ),
        //                 ),
        //               ),
        //             );
        //           },
        //         ),
        //     ],
        //   ),
        // ),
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
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constriants) {
      return series.isEmpty
          ? NoEntries()
          : Container(
              color: Provider.of<ThemeNotifier>(context).currentTheme.bgColor,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Column(
                children: [
                  SizedBox(
                    height: 25.h,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "USAGE",
                          style: GoogleFonts.robotoMono(
                            fontSize: ThemeNotifier.small.minSp,
                            color: Provider.of<ThemeNotifier>(context)
                                .currentTheme
                                .basicAdvanceTextColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        middleWidget,
                        Row(
                          children: [
                            InkWell(
                              splashColor: Provider.of<ThemeNotifier>(context)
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
                                  onSaveChart();
                                }
                              },
                            ),
                            if (!isFullScreen)
                              InkWell(
                                splashColor: Provider.of<ThemeNotifier>(context)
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
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .basicAdvanceTextColor
                                        .withOpacity(0.8),
                                  ),
                                ),
                                onTap: () async {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context2) => BlocProvider.value(
                                        value: BlocProvider.of<DashboardBloc>(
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
                                                color:
                                                    Provider.of<ThemeNotifier>(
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
                            Text(
                              "ALERTS",
                              style: GoogleFonts.robotoMono(
                                fontSize: ThemeNotifier.small.minSp,
                                color: Provider.of<ThemeNotifier>(context)
                                    .currentTheme
                                    .basicAdvanceTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                  // width: isFullScreen
                  //     ? constriants.maxWidth
                  //     : constriants.maxWidth * 1.5,
                  Expanded(
                    // height: constriants.maxHeight -25,
                    child: SfCartesianChart(
                      plotAreaBorderWidth: 0,
                      margin: const EdgeInsets.only(top: 8),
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
                        placeLabelsNearAxisLine: true,
                        initialVisibleMinimum: isFullScreen ? null : 0,
                        initialVisibleMaximum: isFullScreen
                            ? null
                            : isDaily
                                ? 24
                                : 7,
                        axisLine: const AxisLine(width: 0),
                        labelStyle: GoogleFonts.roboto(
                          fontSize: ThemeNotifier.small.minSp,
                          color: Provider.of<ThemeNotifier>(context)
                              .currentTheme
                              .basicAdvanceTextColor,
                        ),
                        majorGridLines: MajorGridLines(
                            width: 1.w,
                            color: Provider.of<ThemeNotifier>(context)
                                .currentTheme
                                .gridLineColor),
                        minimum: 0,
                        maximum: isDaily ? 31 : 11,
                        // Adjusted for daily or monthly
                        interval: 1,
                      ),
                      primaryYAxis: NumericAxis(
                        axisLine: const AxisLine(width: 0),
                        numberFormat: NumberFormat.compact(),
                        majorGridLines: MajorGridLines(
                            width: 1.w,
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
                          axisLine: const AxisLine(width: 0),
                          numberFormat: NumberFormat.compact(),
                          opposedPosition: true,
                          // labelAlignment: LabelAlignment.end,
                          name: 'alert',
                          autoScrollingMode: AutoScrollingMode.start,
                          minimum: 0,
                          maximum: alertMaximum,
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
    });
  }
}
