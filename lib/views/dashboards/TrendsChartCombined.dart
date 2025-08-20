import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../bloc/dashboardBloc/dashboardState.dart';
import '../../theme/theme2.dart';
import '../widgets/containers/CustomMultipleSelectorHorizontal.dart';
import 'TrendsChart.dart';
import 'TrendsTable.dart';

class TrendsChartCombined extends StatefulWidget {
  const TrendsChartCombined({super.key});

  @override
  State<TrendsChartCombined> createState() => _TrendsChartCombinedState();
}

class _TrendsChartCombinedState extends State<TrendsChartCombined> {
  @override
  Widget build(BuildContext context) {
    final dashboardBloc = BlocProvider.of<DashboardBloc>(context);
    
    // Check if we have any filters selected
    final currentProject = dashboardBloc.currentFilters.isNotEmpty && 
                         dashboardBloc.currentFilters.first != null
      ? dashboardBloc.currentFilters.first.toUpperCase()
      : "NO PROJECT SELECTED";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h, bottom: 8.h),
          child: Row(
            children: [
              SvgPicture.asset('assets/icons/project.svg',
                color: Color(0xFF14414e),
                height: 30.h,
              ),
              SizedBox(width: 8.w),
              Text(
                currentProject.toUpperCase(),
                style: TextStyle(
                  color: Provider.of<ThemeNotifier>(context).currentTheme.basicAdvanceTextColor,
                  fontFamily: GoogleFonts.robotoMono().fontFamily,
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  letterSpacing: 0.5.sp
                ),
              ),
            ],
          ),
        ),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
                fit: FlexFit.loose, child: CustomMultipleSelectorHorizontal()),
            // CustomButton(
            //     text: "GET",
            //     dynamicWidth: true,
            //     onPressed: () {
            //       // BlocProvider.of<DashboardBloc>(context).add(GetTrendsData());
            //     })
          ],
        ),
        Container(
          height: 3.minSp,
          color: CommonColors.yellow,
        ),
        Expanded(
          child: BlocBuilder<DashboardBloc, DashboardState>(
              buildWhen: (previous, current) {
            if (current is RefreshDashboard2 || current is RefreshDashboard) {
              return true;
            }
            return false;
          }, builder: (context, state) {
            return TrendsChart(
              key: UniqueKey(),
            );

            // return Container();
          }),
        ),
        Container(
          height: 3.minSp,
          color: CommonColors.yellow,
        ),
        Expanded(
          child: BlocBuilder<DashboardBloc, DashboardState>(
              buildWhen: (previous, current) {
            if (current is RefreshDashboard2 || current is RefreshDashboard) {
              return true;
            }
            return false;
          }, builder: (context, state) {
            return TrendsTable(
                // key: UniqueKey(),
                );
            // return Container();
          }),
        ),
        Container(
          height: 3.h,
          color: CommonColors.yellow,
        ),
      ],
    );
  }
}