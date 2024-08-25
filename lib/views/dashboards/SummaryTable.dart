import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardState.dart';
import 'package:water_metering/theme/theme2.dart';
import 'package:water_metering/utils/new_loader.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/views/widgets/containers/CustomDropDown.dart';

import '../../utils/alert_message.dart';
import '../table/DataGridWidget.dart';

class SummaryTable extends StatefulWidget {
  const SummaryTable({super.key});

  @override
  State<SummaryTable> createState() => _SummaryTableState();
}

class _SummaryTableState extends State<SummaryTable> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        CustomDropDown(
            width1: 60,
            width2: 150,
            onChanged: (String? newValue) async {
              if (newValue != null) {
                int? monthNumber = int.tryParse(newValue);
                if (monthNumber == null) {
                  return false;
                }

                bool shouldChange = await LoaderUtility.showLoader(
                  context,
                  BlocProvider.of<DashboardBloc>(context)
                      .selectMonth(monthNumber)
                      .then((_) => true)
                      .catchError((e) {
                    CustomAlert.showCustomScaffoldMessenger(
                        context, "$e", AlertType.error);
                    return false;
                  }),
                );
                return shouldChange;


              }
            },

            fieldName: "MONTH: ",
            defaultValue: BlocProvider.of<DashboardBloc>(context)
                .selectedMonth
                .toString(),
            valueConvertor: BlocProvider.of<DashboardBloc>(context)
                .convertMonthNumberToText,
            values: BlocProvider.of<DashboardBloc>(context).getMonthNumbers()),
        SizedBox(height: 20.h),
        BlocBuilder<DashboardBloc, DashboardState>(
            buildWhen: (previous, current) {
          if (current is RefreshSummaryPage || current is RefreshSummaryPage2) {
            return true;
          }
          return false;
        }, builder: (context, state) {
          return Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: CommonColors.green,
                width: 0.minSp,
              ),
            ),
            child: Center(
              child: DataGridWidget(
                data: BlocProvider.of<DashboardBloc>(context).summaryData,
                title: "Summary Table",
                bgColor: CommonColors.yellow,
                key: UniqueKey(),
              ),
            ),
          );
        }),
      ],
    );
  }
}
