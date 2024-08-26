import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/rendering.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:water_metering/utils/pok.dart';

import '../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../model/chartModels.dart';
import '../../theme/theme2.dart';
import '../../utils/no_entries.dart';
import '../widgets/containers/exportToExcel.dart';

class TrendsChart extends StatefulWidget {
  TrendsChart({super.key, this.isFullScreen = false});

  bool isFullScreen;

  @override
  _TrendsChartState createState() {
    return _TrendsChartState();
  }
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
      await OpenFile.open(imgFile.path,
          linuxUseGio: false, linuxByProcess: true);
    } catch (e) {
      print(e);
    }
  }

  bool isDaily = false;
  double usageMaximum = 535.7;
  double alertMaximum = 144;

  getAlertScale() {
    if (isDaily) {
      return 3.0;
    }
    return 3.0;
  }

  int indexMonth = 0;
  late GlobalKey<State> globalKey;
  List<Color> listOfLineColor = [
    const Color(0xff45b4d9),
    const Color(0xffe3b039),
    const Color(0xff00bc8a),
  ];

  // List<Color> listOfLineColorsForLineChart = [
  //   const Color(0xff00bc8a),
  //   const Color(0xffe3b039),
  //   const Color(0xff45b4d9),
  // ];
  List<Color> listOfBarColor = [
    const Color(0xffa31420),
    const Color(0xffe42030),
    const Color(0xffec646f),
  ];

  // List<Color> listOfBarColorsForBarChart = [
  //   // Color(0xff000000),
  //   const Color(0xffec646f),
  //   const Color(0xffe42030),
  //   const Color(0xffa31420),
  // ];

  //  monthly x axis labels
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

  @override
  void initState() {
    super.initState();
    isDaily = false;
    if (BlocProvider.of<DashboardBloc>(context).nudronChartData != null) {
      getSeriesMonthly(
          BlocProvider.of<DashboardBloc>(context).nudronChartData!);
    }

    globalKey = GlobalKey<State>();
  }

  List<CartesianSeries<Entries, String>> allSeriesForConvenience = [];

  void getSeriesMonthly(NudronChartMap? dataMap) {
    if (dataMap == null) return;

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

    alertMaximum = maxAlerts.toDouble() * getAlertScale();
    usageMaximum = maxUsages.toDouble() * 1.1;

    int colorIndex = 0;
    allEntries.forEach((year, entries) {
      series.add(ColumnSeries<Entries, String>(
        animationDuration: 200,
        onPointDoubleTap: (ChartPointDetails details) {
          isDaily = true;
          indexMonth = details.pointIndex! + 1;
          getSeriesDaily(dataMap);
          setState(() {});
        },
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.alerts,
        name: "Alerts $year",
        yAxisName: 'alert',
        color: listOfBarColor[colorIndex % listOfBarColor.length],
      ));
      series.add(LineSeries<Entries, String>(
        animationDuration: 200,
        onPointDoubleTap: (ChartPointDetails details) {
          isDaily = true;
          indexMonth = details.pointIndex! + 1;
          getSeriesDaily(dataMap);
          setState(() {});
        },
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.usages,
        yAxisName: 'waterUsage',
        name: "Usages $year",
        color: listOfLineColor[colorIndex % listOfLineColor.length],
      ));
      colorIndex++;
    });

    allSeriesForConvenience = series;
  }

  void getSeriesDaily(NudronChartMap dataMap) {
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
    alertMaximum = maxAlerts.toDouble() * getAlertScale();
    usageMaximum = maxUsages.toDouble() * 1.1;

    // Generating series for each year
    int seriesIndex = 0;
    allEntries.forEach((year, entries) {
      // Column series for alerts
      series.add(ColumnSeries<Entries, String>(
        animationDuration: 200,
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.alerts,
        color: listOfBarColor[seriesIndex % listOfBarColor.length],
        yAxisName: 'alert',
        name: 'Alerts $year',
      ));

      // Line series for usages
      series.add(LineSeries<Entries, String>(
        animationDuration: 200,
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.usages,
        color: listOfLineColor[seriesIndex % listOfLineColor.length],
        yAxisName: 'waterUsage',
        name: 'Usages $year',
      ));
      seriesIndex++;
    });
    allSeriesForConvenience = series;
  }

  TooltipBehavior _createCustomTooltipBehavior(NudronChartMap? dataMap) {
    if (dataMap == null) {
      return TooltipBehavior(
        tooltipPosition: TooltipPosition.pointer,
        activationMode: ActivationMode.singleTap,
        shouldAlwaysShow: false,
        enable: true,
        builder: (dynamic data, dynamic point, dynamic series, int pointIndex,
            int seriesIndex) {
          return Container();
        },
      );
    }
    return TooltipBehavior(
      tooltipPosition: TooltipPosition.pointer,
      activationMode: ActivationMode.singleTap,
      enable: true,
      shouldAlwaysShow: false,
      builder: (dynamic data, dynamic point, dynamic series, int pointIndex,
          int seriesIndex) {
        List<String> tooltipContent = [];
        DateFormat monthFormatter = DateFormat('MMM');
        String x =
            data.x; // Day of the month or Month (as a number or abbreviation)
        int xNumeric;
        if (isDaily) {
          xNumeric = int.parse(
              x); // This is safe because x represents a day as a number
        } else {
          xNumeric = monthFormatter
              .parse(x)
              .month; // Parse the month name to get the month number
        }
        List<int> yearKeys = dataMap.getYearKeys();
        for (int year in yearKeys) {
          NudronChartData2? yearData;
          if (isDaily) {
            // Assuming you have a way to get the month for daily data
            int month = indexMonth;
            yearData = dataMap.getDayData(year, month, xNumeric);
          } else {
            yearData = dataMap.getMonthData(year, xNumeric);
          }

          if (yearData != null) {
            // Add usage and alerts data to tooltip content list
            tooltipContent.add("Usage $year: ${yearData.usage}");
            tooltipContent.add("Alerts $year: ${yearData.alerts}");
          }
        }

        // Sort tooltip content list alphabetically
        tooltipContent.sort();

        // Return a column with flexible height containing sorted tooltip content
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (String content in tooltipContent)
                  Text(content,
                      style: TextStyle(
                          fontFamily: "Roboto",
                          fontSize: 10,
                          color: Provider.of<ThemeNotifier>(context)
                              .currentTheme
                              .basicAdvanceTextColor)),
              ]),
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //                   child:

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: CommonColors.yellow,
          width: 0.minSp,
        ),
      ),
      child: BlocProvider.of<DashboardBloc>(context)
                  .nudronChartData
                  ?.isDataMapEmpty() ??
              true
          ? const NoEntries()
          : Stack(
              children: [
                RepaintBoundary(
                  key: chartKey,
                  child: Container(
                    color: Provider.of<ThemeNotifier>(context)
                        .currentTheme
                        .bgColor,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10.0, vertical: 10),
                      child: SfTheme(
                        data: SfThemeData(
                            brightness: Brightness.dark,
                            chartThemeData: SfChartThemeData(
                              plotAreaBackgroundColor:
                                  Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .bgColor,
                              legendTextColor:
                                  Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                              axisLineColor:
                                  Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                              majorTickLineColor: Colors.transparent,
                              minorTickLineColor: Colors.transparent,
                              majorGridLineColor: Colors.transparent,
                              minorGridLineColor: Colors.transparent,
                              axisLabelColor:
                                  Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                            )),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SizedBox(
                                width: constraints.maxWidth * 1.5,
                                // Makes the chart 50% wider
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 25.h,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Usage",
                                            style: TextStyle(
                                                fontSize: 18.minSp,
                                                color: Provider.of<
                                                            ThemeNotifier>(
                                                        context)
                                                    .currentTheme
                                                    .basicAdvanceTextColor,
                                                fontWeight: FontWeight.w500),
                                          ),
                                          Row(
                                            children: [
                                              isDaily
                                                  ? Padding(
                                                      padding:
                                                          EdgeInsets.only(
                                                              right: 5.w),
                                                      child: GestureDetector(
                                                        onTap: () async {
                                                          isDaily = false;
                                                          allSeriesForConvenience
                                                              .clear();
                                                          getSeriesMonthly(
                                                              BlocProvider.of<
                                                                          DashboardBloc>(
                                                                      context)
                                                                  .nudronChartData!);
                                                          await Future.delayed(
                                                              Duration(
                                                                  milliseconds:
                                                                      200));
                                                          setState(() {});
                                                        },
                                                        child: Icon(
                                                          Icons
                                                              .arrow_back_sharp,
                                                          color: Provider.of<
                                                                      ThemeNotifier>(
                                                                  context)
                                                              .currentTheme
                                                              .basicAdvanceTextColor,
                                                          size: 18.minSp,
                                                        ),
                                                      ),
                                                    )
                                                  : Container(),
                                              Text(
                                                !isDaily
                                                    ? "Monthly Trend"
                                                    : "${xLabelsMonthly[indexMonth - 1]} Trend",
                                                style: TextStyle(
                                                    fontSize: 18.minSp,
                                                    color: Provider.of<
                                                                ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .basicAdvanceTextColor,
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            "Alerts",
                                            style: TextStyle(
                                                fontSize: 18.minSp,
                                                color: Provider.of<
                                                            ThemeNotifier>(
                                                        context)
                                                    .currentTheme
                                                    .basicAdvanceTextColor,
                                                fontWeight: FontWeight.w500),
                                          )
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: SfCartesianChart(
                                        plotAreaBorderWidth: 0,
                                        margin: const EdgeInsets.only(top: 8),
                                        legend: Legend(
                                            isVisible: true,
                                            position: LegendPosition.bottom,
                                            itemPadding: 0,
                                            orientation: LegendItemOrientation
                                                .horizontal,
                                            overflowMode:
                                                LegendItemOverflowMode.none,
                                            legendItemBuilder: (String name,
                                                dynamic series,
                                                dynamic point,
                                                int index) {
                                              return Padding(
                                                padding: const EdgeInsets
                                                    .symmetric(horizontal: 5),
                                                child: SizedBox(
                                                  height: 15,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Container(
                                                        width: 10,
                                                        height: 10,
                                                        color: series.color,
                                                      ),
                                                      const SizedBox(
                                                          width: 2),
                                                      Text(
                                                        name,
                                                        style: GoogleFonts
                                                            .roboto(
                                                          fontSize: 10,
                                                          color: Provider.of<
                                                                      ThemeNotifier>(
                                                                  context)
                                                              .currentTheme
                                                              .basicAdvanceTextColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }),
                                        tooltipBehavior:
                                            _createCustomTooltipBehavior(
                                                BlocProvider.of<
                                                            DashboardBloc>(
                                                        context)
                                                    .nudronChartData),
                                        zoomPanBehavior: ZoomPanBehavior(
                                          enablePanning: true,
                                          enablePinching: true,
                                          // enableDoubleTapZooming: false,
                                          zoomMode: ZoomMode.x,
                                        ),
                                        primaryXAxis: CategoryAxis(
                                          placeLabelsNearAxisLine: true,
                                          axisLine: const AxisLine(width: 0),
                                          minimum: -0.5,
                                          maximum: isDaily
                                              ? DateTime(
                                                      2022, indexMonth + 2, 0)
                                                  .day
                                                  .toDouble()
                                              : 11,
                                          interval: 1,
                                        ),
                                        primaryYAxis: NumericAxis(
                                            axisLine:
                                                const AxisLine(width: 0),
                                            numberFormat:
                                                NumberFormat.compact(),
                                            majorGridLines:
                                                const MajorGridLines(
                                                    width: 0),
                                            opposedPosition: false,
                                            name: 'waterUsage',
                                            minimum: 0,
                                            maximum: usageMaximum,
                                            title: AxisTitle(
                                                text: '',
                                                textStyle: TextStyle(
                                                  color: Provider.of<
                                                              ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .basicAdvanceTextColor,
                                                  fontFamily: 'Roboto',
                                                  fontSize: 12,
                                                ))),
                                        axes: <ChartAxis>[
                                          NumericAxis(
                                              axisLine:
                                                  const AxisLine(width: 0),
                                              numberFormat:
                                                  NumberFormat.compact(),
                                              opposedPosition: true,
                                              name: 'alert',
                                              minimum: 0,
                                              maximum: alertMaximum,
                                              title: AxisTitle(
                                                  text: '',
                                                  textStyle: TextStyle(
                                                    color: Provider.of<
                                                                ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .basicAdvanceTextColor,
                                                    fontFamily: 'Roboto',
                                                    fontSize: 12,
                                                  ))),
                                        ],
                                        series: allSeriesForConvenience,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0.h,
                  left: 0.w,
                  child: Row(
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
                        // color: Provider.of<ThemeNotifier>(context)
                        //     .currentTheme
                        //     .basicAdvanceTextColor.withOpacity(0.8),
                        onTap: () async {
                          bool confirm = await showDialog(
                            context: context,
                            builder: (context2) {
                              return ConfirmationDialog(
                                heading: "Export image",
                                message:
                                    "Do you want to save this chart as an image?",
                              );
                            },
                          );

                          if (confirm == true) {
                            _saveChartAsImage(); // BlocProvider.of<DashboardBloc>(context)
                            //     .exportDataToExcel(data!);
                          }
                        },
                      ),
                      widget.isFullScreen
                          ? Container()
                          : InkWell(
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
                              // color: Provider.of<ThemeNotifier>(context)
                              //     .currentTheme
                              //     .basicAdvanceTextColor.withOpacity(0.8),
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
                                              quarterTurns:
                                                  1, // Rotate 90 degrees
                                              child: TrendsChart(
                                                  isFullScreen:
                                                      true), // Use the same chart widget here
                                            ),
                                          ),
                                        ),
                                      ),
                                    ));
                              },
                            ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
