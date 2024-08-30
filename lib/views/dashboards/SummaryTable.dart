import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardState.dart';
import 'package:water_metering/theme/theme2.dart';
import 'package:water_metering/utils/pok.dart';

import '../table/DataGridWidget.dart';
import '../widgets/containers/BillingFormula.dart';
import '../widgets/containers/CustomMonthDropDown.dart';

class SummaryTable extends StatefulWidget {
  const SummaryTable({super.key});

  @override
  State<SummaryTable> createState() => _SummaryTableState();
}

class _SummaryTableState extends State<SummaryTable> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // CustomMonthDropdown at the top
        const CustomMonthDropdown(),
        Container(
          height: 3.minSp,
          color: CommonColors.green,
        ),
        // BlocBuilder takes the remaining space
        Expanded(
          child: BlocBuilder<DashboardBloc, DashboardState>(
            buildWhen: (previous, current) {
              if (current is RefreshSummaryPage ||
                  current is RefreshSummaryPage2) {
                return true;
              }
              return false;
            },
            builder: (context, state) {
              final data = BlocProvider.of<DashboardBloc>(context).summaryData;

              return Center(
                child: DataGridWidget(
                  data: data,
                  key: UniqueKey(),
                ),
              );
            },
          ),
        ),

        Container(
          height: 3.minSp,
          color: CommonColors.green,
        ),
        // BillingFormula at the bottom
        const BillingFormula(),
        Container(
          height: 2.h,
          color: const Color(0xFFB3B3B3),
        ),
      ],
    );
  }
}
