import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/theme/theme2.dart';

import '../table/DataGridWidget.dart';

class TrendsTable extends StatelessWidget {
  const TrendsTable({super.key});

  @override
  Widget build(BuildContext context) {
    return DataGridWidget(
      data: BlocProvider.of<DashboardBloc>(context).trendsData,
      title: "Trends Table",
      bgColor: CommonColors.yellow,
      key: UniqueKey(),
    );
  }
}
