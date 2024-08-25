import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/utils/no_entries.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/views/table/fields/IconHeader.dart';
import '../../theme/theme2.dart';

import '../widgets/containers/customButton.dart';
import 'fields/ChamferedTextWidget.dart';

class DataGridWidget extends StatelessWidget {
  final Color bgColor;
  final String title;
  final List<dynamic>? data;
  @override
  final UniqueKey key;

  DataGridWidget(
      {this.bgColor = CommonColors.green,
      required this.title,
      required this.data,
      required this.key});

  var effectiveRows = [];

  var headers = [];

  void buildDataGridRows() {
    if (data != null && data!.isNotEmpty) {
      effectiveRows = data?[1] ?? [];
      headers = data?[0] ?? [];
    }
  }

  double everyColumnWidth = 100;

  @override
  Widget build(BuildContext context) {
    buildDataGridRows();
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: GestureDetector(
        onLongPress: () async {
          if (data == null || data!.isEmpty) return;
          //confirmation dialog
          bool a = await showDialog(
            context: context,
            builder: (context2) {
              return Dialog(
                insetPadding: const EdgeInsets.all(0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0.0),
                ),
                child: Container(
                  decoration: BoxDecoration(
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .dialogBG,
                      // borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .gridLineColor,
                        width: 0.minSp,
                      )),
                  width: 350.w,
                  // height: 227.h,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ChamferedTextWidget2(
                          text: "EXPORT TO EXCEL",
                          borderColor: Provider.of<ThemeNotifier>(context)
                              .currentTheme
                              .gridLineColor,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Text(
                          "Do you want to export Trends data to excel?",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.robotoMono(
                            textStyle: TextStyle(
                              fontSize: ThemeNotifier.small.minSp,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .basicAdvanceTextColor,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          CustomButton(
                            text: "CANCEL",
                            onPressed: () {
                              Navigator.of(context2).pop(false);
                            },
                            isRed: true,
                          ),
                          CustomButton(
                            text: "CONFIRM",
                            onPressed: () {
                              Navigator.of(context2).pop(true);
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              );
            },
          );

          if (a == true) {
            BlocProvider.of<DashboardBloc>(context).exportTrendsDataToExcel();
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            data == null || data!.isEmpty
                ? Center(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 50.h, horizontal: 20.w),
                      child: const NoEntries(),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      children: [
                        Row(
                          children: List.generate(
                            headers.length,
                            (index) => Container(
                              height: 41.h,
                              decoration: BoxDecoration(
                                color: Provider.of<ThemeNotifier>(context)
                                    .currentTheme
                                    .onSecondaryContainer,
                                border: Border(
                                  right: BorderSide(
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .gridLineColor,
                                    width:
                                        index == headers.length - 1 ? 0 : 3.minSp,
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
                              padding: EdgeInsets.symmetric(horizontal: 11.w),
                              width: everyColumnWidth.w,
                              child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: HeaderWidget(
                                    title: headers[index],
                                  )),
                            ),
                          ),
                        ),
                        Column(
                          children: List.generate(effectiveRows.length, (index) {
                            return Container(
                              color: index % 2 == 1
                                  ? Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .onSecondaryContainer
                                  : Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .primaryContainer,
                              child: Row(
                                children: List.generate(
                                  effectiveRows[index].length,
                                  (index2) => Container(
                                    height: 41.h,
                                    decoration: BoxDecoration(
                                      border: Border(
                                        right: BorderSide(
                                          color:
                                              Provider.of<ThemeNotifier>(context)
                                                  .currentTheme
                                                  .gridLineColor,
                                          width: index2 ==
                                                  effectiveRows[index].length - 1
                                              ? 0
                                              : 3.minSp,
                                        ),
                                        bottom: BorderSide(
                                          color:
                                              Provider.of<ThemeNotifier>(context)
                                                  .currentTheme
                                                  .gridLineColor,
                                          width: index == effectiveRows.length - 1
                                              ? 0
                                              : 3.minSp,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 11.w),
                                    width: everyColumnWidth.w,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Text(
                                        effectiveRows[index][index2].toString(),
                                        style: GoogleFonts.robotoMono(
                                          textStyle: TextStyle(
                                            fontSize: ThemeNotifier.medium.minSp,
                                            color: Provider.of<ThemeNotifier>(
                                                    context)
                                                .currentTheme
                                                .tableText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
