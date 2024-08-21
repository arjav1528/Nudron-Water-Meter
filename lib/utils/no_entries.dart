import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../theme/theme2.dart';
class NoEntries extends StatelessWidget {
  const NoEntries({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/icons/noentries.svg',
            height: 114.minSp,
            width: 114.minSp,
            color:
            Provider.of<ThemeNotifier>(context).currentTheme.noEntriesColor,
          ),
          SizedBox(height: 20.h),
          Text(
            "NO ENTRIES FOUND",
            style: GoogleFonts.robotoMono(
                fontSize: ThemeNotifier.small.minSp,
                color: Provider.of<ThemeNotifier>(context)
                    .currentTheme
                    .noEntriesColor,
                fontWeight: FontWeight.w400),
          )
        ],
      ),
    );
  }
}
