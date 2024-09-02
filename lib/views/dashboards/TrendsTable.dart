import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/theme/theme2.dart';
import 'package:water_metering/utils/pok.dart';

import '../table/DataGridWidget.dart';

class TrendsTable extends StatelessWidget {
  const TrendsTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: CommonColors.yellow,
          width: 0.minSp,
        ),
      ),
      child: Center(
        child: DataGridWidget(
          data: BlocProvider.of<DashboardBloc>(context).trendsData,
          columnsToTakeHeaderWidthAndExtraPadding: {
            0: 20,
          },
          key: UniqueKey(),
        ),
      ),
    );
  }
}
