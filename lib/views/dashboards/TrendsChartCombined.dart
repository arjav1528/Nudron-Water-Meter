import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:water_metering/views/widgets/containers/customButton.dart';

import '../widgets/containers/CustomMultipleSelectorHorizontal.dart';
import 'TrendsTable.dart';

class TrendsChartCombined extends StatefulWidget {
  const TrendsChartCombined({super.key});

  @override
  State<TrendsChartCombined> createState() => _TrendsChartCombinedState();
}

class _TrendsChartCombinedState extends State<TrendsChartCombined> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: CustomMultipleSelectorHorizontal()),
            // CustomButton(
            //     text: "GET",
            //     dynamicWidth: true,
            //     onPressed: () {
            //       // BlocProvider.of<DashboardBloc>(context).add(GetTrendsData());
            //     })
          ],
        ),
        SizedBox(height: 10.h),

        SizedBox(height: 10.h),
        const TrendsTable(),
        // TrendsChart(),
      ],
    );
  }
}
