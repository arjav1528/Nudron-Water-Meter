import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/theme/theme2.dart';

import '../table/DataGridWidget.dart';

class SummaryTable extends StatelessWidget {
  const SummaryTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text("Month selector"),
        DataGridWidget(
          data: BlocProvider.of<DashboardBloc>(context).summaryData,
          title: "Summary Table",
          bgColor: CommonColors.green,
          key: UniqueKey(),
        ),
      ],
    );
  }
}
