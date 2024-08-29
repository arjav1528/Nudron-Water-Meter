import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';
import '../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../theme/theme2.dart';
import '../../utils/no_entries.dart';
import '../../utils/scrollConfig.dart';
import '../widgets/containers/exportToExcel.dart';
import 'fields/IconHeader.dart';

class DataGridWidget extends StatelessWidget {
  List<dynamic>? data;

  DataGridWidget({
    super.key,
    required this.data,
  });

  final ScrollController _verticalScrollController1 = ScrollController();
  final ScrollController _verticalScrollController2 = ScrollController();
  final ScrollController _horizontalScrollController1 = ScrollController();
  final ScrollController _horizontalScrollController2 = ScrollController();

  List<double> columnWidths = [];

  double calculateTextWidth(String text, {bool isHeader = false}) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: isHeader
            ? GoogleFonts.robotoMono(
                fontSize: ThemeNotifier.medium.minSp,
                fontWeight: FontWeight.bold,
                height: 1.2, // Reduced line height
                letterSpacing: 0.5, // Matching spacing with the Text widget
              )
            : GoogleFonts.robotoMono(
                fontSize: ThemeNotifier.medium.minSp,
                height: 1.2,
                fontWeight: FontWeight.normal,
                letterSpacing: 0.5,
              ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    // No longer multiplying the width excessively
    return textPainter.width +
        22 +
        3.minSp; // Add small padding to account for edges
  }

  void calculateColumnWidths() {
    if (data != null && data!.isNotEmpty) {
      var headers = data![0];
      var rows = data![1];

      columnWidths = List.generate(headers.length, (index) {
        double headerWidth =
            calculateTextWidth(headers[index].toString(), isHeader: true);
        double maxDataWidth = rows.fold<double>(
          0.0,
          (prev, row) {
            double cellWidth = row[index] != null
                ? calculateTextWidth(row[index].toString())
                : 0.0;
            return max<double>(prev, cellWidth);
          },
        );
        return max(headerWidth, maxDataWidth);
      });
    }
  }

  void syncScrollControllers(
      ScrollController controller1, ScrollController controller2) {
    controller1.addListener(() {
      if (controller1.hasClients &&
          controller2.hasClients &&
          controller1.offset != controller2.offset) {
        controller2.jumpTo(controller1.offset);
      }
    });

    controller2.addListener(() {
      if (controller2.hasClients &&
          controller1.hasClients &&
          controller2.offset != controller1.offset) {
        controller1.jumpTo(controller2.offset);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    calculateColumnWidths();

    syncScrollControllers(
        _verticalScrollController1, _verticalScrollController2);
    syncScrollControllers(
        _horizontalScrollController1, _horizontalScrollController2);

    return data == null || data!.isEmpty
        ? Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 50.h, horizontal: 20.w),
              child: const NoEntries(),
            ),
          )
        : ScrollConfiguration(
            behavior: NoBounceScrollBehavior(),
            child: Stack(
              children: [
                IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row including the top-left cell
                      Row(
                        children: [
                          Container(
                            height: 41.h,
                            width: columnWidths[0],
                            decoration: BoxDecoration(
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .onSecondaryContainer,
                              border: Border(
                                right: BorderSide(
                                  color: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .gridLineColor,
                                  width: 3.minSp,
                                ),
                                bottom: BorderSide(
                                  color: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .gridLineColor,
                                  width: 3.minSp,
                                ),
                              ),
                            ),
                            alignment: Alignment.center,
                            padding: EdgeInsets.symmetric(horizontal: 11),
                            child: HeaderWidget(
                              title: data![0][0].toString(),
                            ),
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              controller: _horizontalScrollController1,
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(
                                  data![0].length - 1,
                                  (index) => Container(
                                    height: 41.h,
                                    width: columnWidths[index + 1],
                                    decoration: BoxDecoration(
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .onSecondaryContainer,
                                      border: Border(
                                        right: BorderSide(
                                          color: Provider.of<ThemeNotifier>(
                                                  context)
                                              .currentTheme
                                              .gridLineColor,
                                          width:
                                              index == columnWidths.length - 2
                                                  ? 0
                                                  : 3.minSp,
                                        ),
                                        bottom: BorderSide(
                                          color: Provider.of<ThemeNotifier>(
                                                  context)
                                              .currentTheme
                                              .gridLineColor,
                                          width: 3.minSp,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 11),
                                    child: HeaderWidget(
                                      title: data![0][index + 1].toString(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Main Grid Content with Scrollable Rows
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // First Column (Scrollable Vertically)
                            SingleChildScrollView(
                              controller: _verticalScrollController1,
                              scrollDirection: Axis.vertical,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children:
                                    List.generate(data![1].length, (index) {
                                  return Container(
                                    height: 41.h,
                                    width: columnWidths[0],
                                    decoration: BoxDecoration(
                                      color: index % 2 == 1
                                          ? Provider.of<ThemeNotifier>(context)
                                              .currentTheme
                                              .onSecondaryContainer
                                          : Provider.of<ThemeNotifier>(context)
                                              .currentTheme
                                              .primaryContainer,
                                      border: Border(
                                        right: BorderSide(
                                          color: Provider.of<ThemeNotifier>(
                                                  context)
                                              .currentTheme
                                              .gridLineColor,
                                          width: 3
                                              .minSp, // Divider between first column and the rest
                                        ),
                                        bottom: BorderSide(
                                          color: Provider.of<ThemeNotifier>(
                                                  context)
                                              .currentTheme
                                              .gridLineColor,
                                          width: index == data![1].length - 1
                                              ? 0
                                              : 3.minSp,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 11),
                                    child: Text(
                                      data![1][index][0].toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.robotoMono(
                                        fontSize: ThemeNotifier.medium.minSp,
                                        height: 1.2,
                                        fontWeight: FontWeight.normal,
                                        letterSpacing: 0.5,
                                        color:
                                            Provider.of<ThemeNotifier>(context)
                                                .currentTheme
                                                .tableText,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            // Main Grid Content (excluding first column)
                            Expanded(
                              child: SingleChildScrollView(
                                controller: _verticalScrollController2,
                                scrollDirection: Axis.vertical,
                                child: SingleChildScrollView(
                                  controller: _horizontalScrollController2,
                                  scrollDirection: Axis.horizontal,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children:
                                        List.generate(data![1].length, (index) {
                                      return Row(
                                        children: List.generate(
                                            data![1][index].length - 1,
                                            (index2) {
                                          return Container(
                                            height: 41.h,
                                            width: columnWidths[index2 + 1],
                                            decoration: BoxDecoration(
                                              color: index % 2 == 1
                                                  ? Provider.of<ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .onSecondaryContainer
                                                  : Provider.of<ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .primaryContainer,
                                              border: Border(
                                                right: BorderSide(
                                                  color: Provider.of<
                                                              ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .gridLineColor,
                                                  width: index2 ==
                                                          data![1][index]
                                                                  .length -
                                                              2
                                                      ? 0
                                                      : 3.minSp,
                                                ),
                                                bottom: BorderSide(
                                                  color: Provider.of<
                                                              ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .gridLineColor,
                                                  width: index ==
                                                          data![1].length - 1
                                                      ? 0
                                                      : 3.minSp,
                                                ),
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 11),
                                            child: Text(
                                              data![1][index][index2 + 1]
                                                  .toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.robotoMono(
                                                fontSize:
                                                    ThemeNotifier.medium.minSp,
                                                height: 1.2,
                                                fontWeight: FontWeight.normal,
                                                letterSpacing: 0.5,
                                                color:
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .tableText,
                                              ),
                                            ),
                                          );
                                        }),
                                      );
                                    }),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (data != null && data!.isNotEmpty)
                  Positioned(
                    top: 0.h,
                    left: 0.w,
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
                          Icons.download,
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
                              heading: "Export to Excel",
                              message: "Export table to excel?".toUpperCase(),
                            );
                          },
                        );

                        if (confirm == true) {
                          BlocProvider.of<DashboardBloc>(context)
                              .exportDataToExcel(data!);
                        }
                      },
                    ),
                  ),
              ],
            ),
          );
  }
}
