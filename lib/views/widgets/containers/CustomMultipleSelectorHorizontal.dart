import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../../theme/theme2.dart';
import '../../../utils/alert_message.dart';
import '../../../utils/new_loader.dart';

class CustomMultipleSelectorHorizontal extends StatefulWidget {
  CustomMultipleSelectorHorizontal({Key? key}) : super(key: key);

  @override
  State<CustomMultipleSelectorHorizontal> createState() =>
      _CustomMultipleSelectorHorizontalState();
}

class _CustomMultipleSelectorHorizontalState
    extends State<CustomMultipleSelectorHorizontal> {
  String? selectedProject;
  List<String?> selectedFilters = [null, null, null];

  setSelectedFilters(int depth) {
    selectedFilters.clear();
    for (int i = 0; i < depth; i++) {
      selectedFilters.add(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final dashboardBloc = BlocProvider.of<DashboardBloc>(context);
      var projects = dashboardBloc.projects;
      var filterData = dashboardBloc.filterData;
      var levels = filterData?.levels ?? [];
      setSelectedFilters(levels.length);
      final availableWidth = constraints.maxWidth;
      var dropdownWidth = min(150.w, availableWidth / (levels.length + 1));
      print("Dropdown Width: $dropdownWidth $selectedFilters");
      return SizedBox(
        height: 50.91.h,
        width: dropdownWidth * (levels.length + 1),
        // decoration: const BoxDecoration(
        //   image: DecorationImage(
        //     image: AssetImage("assets/images/basic_advance.png"),
        //     fit: BoxFit.fill,
        //   ),
        // ),
        child: Stack(
          children: [
            Image.asset(
              "assets/images/basic_advance.png",
              fit: BoxFit.fill,
              width: dropdownWidth * (levels.length + 1),
              height: 50.91.h,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Project Dropdown
                  Container(
                    child: CustomDropDownWidget2(
                      width: min(dropdownWidth, 200.w),
                      value: selectedProject,
                      items: projects,
                      hint: "Project",
                      isLast: levels.isEmpty,
                      onChanged: (value) async {
                        int selectedIndex = projects.indexOf(value!);
                        LoaderUtility.showLoader(
                          context,
                          dashboardBloc.selectProject(selectedIndex),
                        ).then((_) {
                          setState(() {
                            selectedProject = value;
                          });
                        }).catchError((e) {
                          CustomAlert.showCustomScaffoldMessenger(
                              context, e.toString(), AlertType.error);
                        });
                      },
                    ),
                  ),
                  // Filters Dropdowns
                  if (selectedProject != null && levels.isNotEmpty)
                    ...List.generate(levels.length, (index) {
                      List<String> items = _getFilterItems(index);
                      return CustomDropDownWidget2(
                        width: dropdownWidth,
                        value: selectedFilters[index],
                        items: items,
                        isLast: index == levels.length - 1,
                        hint: levels[index],
                        onChanged: (value) {
                          if (value == null ||
                              value == selectedFilters[index]) {
                            return;
                          }
                          selectedFilters[index] = value;
                          // Reset the lower levels if a higher level is changed
                          for (int i = index + 1;
                              i < selectedFilters.length;
                              i++) {
                            selectedFilters[i] = null;
                          }
                          print("Selected Filters: $selectedFilters");
                          dashboardBloc.updateSelectedFilters(selectedFilters);
                        },
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  List<String> _getFilterItems(int level) {
    final dashboardBloc = BlocProvider.of<DashboardBloc>(context);
    var nestedLevels = dashboardBloc.filterData?.nestedLevels;

    if (nestedLevels == null ||
        level >= dashboardBloc.filterData!.levels.length) {
      return [];
    }

    dynamic currentLevel = nestedLevels;

    // Traverse the nested levels based on the selected filters
    for (int i = 0; i < level; i++) {
      if (selectedFilters[i] != null && currentLevel != null) {
        currentLevel =
            currentLevel[selectedFilters[i]] as Map<String, dynamic>?;
      }
    }

    // If we're at the last level, return the list of options
    if (level == dashboardBloc.filterData!.levels.length - 1 &&
        currentLevel is List<String>) {
      return currentLevel;
    }

    // Otherwise, return the keys at the current map level
    if (currentLevel != null && currentLevel is Map<dynamic, dynamic>) {
      return currentLevel.keys.toList().cast<String>();
    }

    return [];
  }

  Widget _buildDropdown(
    BuildContext context, {
    required double width,
    required String? value,
    required List<String> items,
    required String hint,
    required Function(String?) onChanged,
    bool isLast = false, // New parameter to check if it's the last dropdown
  }) {
    return Container(
      // color: Colors.red,
      child: Row(
        children: [
          DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isDense: true,
              enableFeedback: false,
              buttonSplashColor: Colors.transparent,
              buttonPadding: EdgeInsets.zero,
              dropdownPadding: EdgeInsets.symmetric(vertical: 0.h),
              itemHeight: 40.h,
              itemPadding: EdgeInsets.zero,
              dropdownMaxHeight: 200.h,
              dropdownWidth: width,
              customButton: Container(
                width: width - (isLast ? 0 : 1.w),
                height: 40.h,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: width - 30.minSp - (isLast ? 0 : 1.w),
                      // color: Colors.red,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: Text(
                            value ?? hint,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.robotoMono(
                              fontSize: ThemeNotifier.small.minSp,
                              color: value == null
                                  ? Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .textfieldCursorColor
                                  : Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      // color: Colors.green,
                      child: Icon(
                        Icons.arrow_drop_down,
                        size: 30.minSp,
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .basicAdvanceTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              value: value,
              items: items.map<DropdownMenuItem<String>>((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Column(
                    children: [
                      Container(
                        width: width,
                        height: 39.5.h,
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .primaryContainer,
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 8.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            item,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.robotoMono(
                              fontSize: ThemeNotifier.small.minSp,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .basicAdvanceTextColor,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 0.5.h,
                        color: CommonColors.blue,
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (valuenew) {
                setState(() {
                  value = valuenew;
                });
                onChanged(valuenew);
              },
            ),
          ),
          if (!isLast)
            Container(
              height: 50.91.h,
              width: 1.w,
              color: CommonColors.blue,
            ),
        ],
      ),
    );
  }
}

class CustomDropDownWidget2 extends StatefulWidget {
  CustomDropDownWidget2({
    super.key,
    required this.width,
    required this.value,
    required this.items,
    required this.hint,
    required this.onChanged,
    this.isLast = false, // New parameter to check if it's the last dropdown
  });

  double width;
  String? value;
  List<String> items;
  String hint;
  Function(String?) onChanged;
  bool isLast;

  @override
  State<CustomDropDownWidget2> createState() => _CustomDropDownWidget2State();
}

class _CustomDropDownWidget2State extends State<CustomDropDownWidget2> {
  @override
  Widget build(BuildContext context) {
    return Container(
      // color: Colors.red,
      child: Row(
        children: [
          DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isDense: true,
              enableFeedback: false,
              buttonSplashColor: Colors.transparent,
              buttonPadding: EdgeInsets.zero,
              dropdownPadding: EdgeInsets.symmetric(vertical: 0.h),
              itemHeight: 40.h,
              itemPadding: EdgeInsets.zero,
              dropdownMaxHeight: 200.h,
              dropdownWidth: widget.width,
              customButton: Container(
                width: widget.width - (widget.isLast ? 0 : 1.w),
                height: 40.h,
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width:
                          widget.width - 30.minSp - (widget.isLast ? 0 : 1.w),
                      // color: Colors.red,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Padding(
                          padding: EdgeInsets.only(left: 8.w),
                          child: Text(
                            widget.value ?? widget.hint,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.robotoMono(
                              fontSize: ThemeNotifier.small.minSp,
                              color: widget.value == null
                                  ? Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .textfieldCursorColor
                                  : Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .basicAdvanceTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      // color: Colors.green,
                      child: Icon(
                        Icons.arrow_drop_down,
                        size: 30.minSp,
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .basicAdvanceTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              value: widget.value,
              items: widget.items.map<DropdownMenuItem<String>>((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Column(
                    children: [
                      Container(
                        width: widget.width,
                        height: 39.5.h,
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .primaryContainer,
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 8.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            item,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.robotoMono(
                              fontSize: ThemeNotifier.small.minSp,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .basicAdvanceTextColor,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: 0.5.h,
                        color: CommonColors.blue,
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (valuenew) {
                setState(() {
                  widget.value = valuenew;
                });
                widget.onChanged(valuenew);
              },
            ),
          ),
          if (!widget.isLast)
            Container(
              height: 50.91.h,
              width: 1.w,
              color: CommonColors.blue,
            ),
        ],
      ),
    );
  }
}
