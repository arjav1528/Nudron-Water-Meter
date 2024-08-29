import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/rendering.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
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

  final bool isFullScreen;

  @override
  _TrendsChartState createState() => _TrendsChartState();
}

class _TrendsChartState extends State<TrendsChart> {
  final GlobalKey chartKey = GlobalKey();
  List<CartesianSeries<Entries, String>> monthlySeries = [];
  List<CartesianSeries<Entries, String>> dailySeries = [];
  bool isDaily = false;
  double usageMaximum = 535.7;
  double alertMaximum = 144;
  int indexMonth = 0;

  @override
  void initState() {
    super.initState();
    isDaily = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        if (BlocProvider.of<DashboardBloc>(context).nudronChartData != null) {
          _getSeriesMonthly(
              BlocProvider.of<DashboardBloc>(context).nudronChartData!);
        }
      }
    });
  }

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
    const Color(0xffe3b039),
    const Color(0xff00bc8a),
  ];
  double animationDuration = 200;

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

    alertMaximum = maxAlerts.toDouble() * _getAlertScale();
    usageMaximum = maxUsages.toDouble() * 1.1;

    int colorIndex = 0;
    allEntries.forEach((year, entries) {
      series.add(ColumnSeries<Entries, String>(
        animationDuration: animationDuration,
        onPointDoubleTap: (ChartPointDetails details) async {
          switchToDaily(details.pointIndex! + 1, dataMap);
        },
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.alerts,
        name: "Alerts $year",
        yAxisName: 'alert',
        color: listOfBarColor[colorIndex % listOfBarColor.length],
      ));
      series.add(LineSeries<Entries, String>(
        animationDuration: animationDuration,
        onPointDoubleTap: (ChartPointDetails details) {
          switchToDaily(details.pointIndex! + 1, dataMap);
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

    setState(() {
      monthlySeries = series;
    });
  }

  void _getSeriesDaily(NudronChartMap dataMap) {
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
    alertMaximum = maxAlerts.toDouble() * _getAlertScale();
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
        name: 'Alerts $year',
      ));

      // Line series for usages
      series.add(LineSeries<Entries, String>(
        animationDuration: animationDuration,
        dataSource: entries,
        xValueMapper: (Entries data, _) => data.x,
        yValueMapper: (Entries data, _) => data.usages,
        color: listOfLineColor[seriesIndex % listOfLineColor.length],
        yAxisName: 'waterUsage',
        name: 'Usages $year',
      ));
      seriesIndex++;
    });

    setState(() {
      dailySeries = series;
    });
  }

  double _getAlertScale() {
    return 3;
  }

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
           linuxByProcess: true);
    } catch (e) {
      print(e);
    }
  }

  TooltipBehavior _createCustomTooltipBehavior(NudronChartMap? dataMap) {
    return TooltipBehavior(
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

        if (isDaily) {
          xNumeric = int.parse(x); // Parse day as integer
        } else {
          // Convert month abbreviation to month number
          xNumeric = monthFormatter.parse(x.replaceAll('*', '')).month;
        }

        List<int> yearKeys = dataMap.getYearKeys();
        for (int year in yearKeys) {
          NudronChartData2? yearData;
          if (isDaily) {
            int month = indexMonth;
            yearData = dataMap.getDayData(year, month, xNumeric);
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

  switchToDaily(int indexMonthNew, NudronChartMap dataMap) {
    setState(() {
      isDaily = true;
      indexMonth = indexMonthNew;
      _getSeriesDaily(dataMap);
    });
  }

  switchBackToMonthly() {
    setState(() {
      isDaily = false;
      _getSeriesMonthly(
          BlocProvider.of<DashboardBloc>(context).nudronChartData!);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                              axisLineColor: Provider.of<ThemeNotifier>(context)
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
                                width: constraints.maxWidth *
                                    (widget.isFullScreen ? 1 : 1.5),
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
                                                color:
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .basicAdvanceTextColor,
                                                fontWeight: FontWeight.w500),
                                          ),
                                          Row(
                                            children: [
                                              if (isDaily)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                      right: 5.w),
                                                  child: GestureDetector(
                                                    onTap: () async {
                                                      switchBackToMonthly();
                                                    },
                                                    child: Icon(
                                                      Icons.arrow_back_sharp,
                                                      color: Provider.of<
                                                                  ThemeNotifier>(
                                                              context)
                                                          .currentTheme
                                                          .basicAdvanceTextColor,
                                                      size: 18.minSp,
                                                    ),
                                                  ),
                                                ),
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
                                                color:
                                                    Provider.of<ThemeNotifier>(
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
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 5),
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
                                                      const SizedBox(width: 2),
                                                      Text(
                                                        name,
                                                        style:
                                                            GoogleFonts.roboto(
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
                                        // tooltipBehavior:
                                        // _createCustomTooltipBehavior(
                                        //     BlocProvider.of<DashboardBloc>(
                                        //         context)
                                        //         .nudronChartData),
                                        zoomPanBehavior: ZoomPanBehavior(
                                          enablePanning: true,
                                          enablePinching: true,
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
                                            axisLine: const AxisLine(width: 0),
                                            numberFormat:
                                                NumberFormat.compact(),
                                            majorGridLines:
                                                const MajorGridLines(width: 0),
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
                                        series: isDaily
                                            ? dailySeries
                                            : monthlySeries,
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
                        onTap: () async {
                          bool confirm = await showDialog(
                            context: context,
                            builder: (context2) {
                              return ConfirmationDialog(
                                heading: "Export image",
                                message:
                                    "Do you want to save this chart as an image?".toUpperCase(),
                              );
                            },
                          );

                          if (confirm == true) {
                            _saveChartAsImage();
                          }
                        },
                      ),
                      if (!widget.isFullScreen)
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
                                  value:
                                      BlocProvider.of<DashboardBloc>(context),
                                  child: Scaffold(
                                    backgroundColor:
                                        Provider.of<ThemeNotifier>(context)
                                            .currentTheme
                                            .bgColor,
                                    appBar: AppBar(
                                      backgroundColor:
                                          Provider.of<ThemeNotifier>(context)
                                              .currentTheme
                                              .bgColor,
                                      title: Text('Fullscreen Chart',
                                          style: TextStyle(
                                              color: Provider.of<ThemeNotifier>(
                                                      context)
                                                  .currentTheme
                                                  .basicAdvanceTextColor)),
                                    ),
                                    body: Center(
                                      child: RotatedBox(
                                        quarterTurns: 1, // Rotate 90 degrees
                                        child: TrendsChart(isFullScreen: true),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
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
