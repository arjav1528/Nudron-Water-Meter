import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/no_entries.dart';
import 'package:water_metering/utils/pok.dart';
import '../../theme/theme2.dart';

import 'fields/ChamferedTextWidget.dart';

class DataGridWidget extends StatelessWidget {
  final Color bgColor;
  final String title;
  final List<List<dynamic>>? data;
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

  double everyColumnWidth = 60;

  @override
  Widget build(BuildContext context) {
    buildDataGridRows();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChamferedTextWidget(
          text: title,
          fillColor: Provider.of<ThemeNotifier>(context).currentTheme.bgColor,
          bgColor: Provider.of<ThemeNotifier>(context)
              .currentTheme
              .onSecondaryContainer,
          borderColor: bgColor,
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: bgColor,
              width: 3.minSp,
            ),
          ),
          child: data == null || data!.isEmpty
              ? Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
                  child: const NoEntries(),
                )
              : LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    return SingleChildScrollView(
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
                                alignment: Alignment.centerLeft,
                                padding: EdgeInsets.symmetric(horizontal: 11.w),
                                width: everyColumnWidth.w,
                                child: Text(
                                  headers[index].toString(),
                                  style: GoogleFonts.robotoMono(
                                    textStyle: TextStyle(
                                      fontSize: ThemeNotifier.medium.minSp,
                                      fontWeight: FontWeight.bold,
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .gridHeadingColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: 8 * 41.h, // Limit to 8 rows
                            ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Column(
                                children: List.generate(effectiveRows.length,
                                    (index) {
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
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .gridLineColor,
                                                width: 3.minSp,
                                              ),
                                              bottom: BorderSide(
                                                color:
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .gridLineColor,
                                                width: 3.minSp,
                                              ),
                                            ),
                                          ),
                                          alignment: Alignment.centerLeft,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 11.w),
                                          width: everyColumnWidth.w,
                                          child: Text(
                                            effectiveRows[index][index2]
                                                .toString(),
                                            style: GoogleFonts.robotoMono(
                                              textStyle: TextStyle(
                                                fontSize:
                                                    ThemeNotifier.medium.minSp,
                                                color:
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .tableText,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
