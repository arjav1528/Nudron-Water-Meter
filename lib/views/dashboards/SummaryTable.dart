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
import '../widgets/containers/CustomMonthDropDown.dart';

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
        CustomMonthDropdown(),
        Container(
          height: 3.minSp,
          color: CommonColors.green,
        ),
        // SizedBox(height: 20.h),
        BlocBuilder<DashboardBloc, DashboardState>(
            buildWhen: (previous, current) {
          if (current is RefreshSummaryPage || current is RefreshSummaryPage2) {
            return true;
          }
          return false;
        }, builder: (context, state) {
          return Center(
            child: DataGridWidget(
              data: BlocProvider.of<DashboardBloc>(context).summaryData,
              title: "Summary Table",
              bgColor: CommonColors.yellow,
              key: UniqueKey(),
            ),
          );
        }),
      ],
    );
  }
}
