import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:date_picker_plus/date_picker_plus.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/views/widgets/containers/titleWidget.dart';
import '../../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../../theme/theme2.dart';
import '../../../utils/alert_message.dart';
import '../../../utils/new_loader.dart';
import 'customButton.dart';

class CustomDateRangePicker extends StatefulWidget {
  const CustomDateRangePicker({super.key});

  @override
  _CustomDateRangePickerState createState() => _CustomDateRangePickerState();
}

class _CustomDateRangePickerState extends State<CustomDateRangePicker> {
  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    // Set default date range to current month, ensuring it's within valid range
    final now = DateTime.now();
    final minDate = DateTime(2020, 1, 1);
    final maxDate = DateTime(now.year, now.month, now.day);

    // Default to current month, but ensure it's within bounds
    DateTime defaultStart = DateTime(now.year, now.month, 1);
    DateTime defaultEnd = DateTime(now.year, now.month + 1, 0);

    // Adjust if default dates are out of bounds
    if (defaultStart.isBefore(minDate)) {
      defaultStart = minDate;
    }
    if (defaultEnd.isAfter(maxDate)) {
      defaultEnd = maxDate;
    }

    startDate = defaultStart;
    endDate = defaultEnd;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        color: Provider.of<ThemeNotifier>(context).currentTheme.dropDownColor,
        child: InkWell(
          onTap: _showDateRangePicker,
          splashFactory: InkRipple.splashFactory,
          splashColor: Provider.of<ThemeNotifier>(context, listen: false)
              .currentTheme
              .splashColor,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: CommonColors.green,
                  width: 12.minSp,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      startDate != null && endDate != null
                          ? "${DateFormat('MMM dd').format(startDate!)} - ${DateFormat('MMM dd, yyyy').format(endDate!)}"
                          : "Select Month Range",
                      style: GoogleFonts.robotoMono(
                        fontSize: ThemeNotifier.small.minSp,
                        color: Provider.of<ThemeNotifier>(context)
                            .currentTheme
                            .basicAdvanceTextColor,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today,
                    color: Provider.of<ThemeNotifier>(context)
                        .currentTheme
                        .basicAdvanceTextColor,
                    size: 20.minSp,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDateRangePicker() async {
    try {
      // Ensure dates are within valid range
      final now = DateTime.now();
      final minDate = DateTime(2020, 1, 1);
      final maxDate = DateTime(now.year, now.month, now.day);

      // Validate and adjust current dates if needed
      DateTime? validStartDate = startDate;
      DateTime? validEndDate = endDate;

      if (validStartDate != null && validStartDate.isBefore(minDate)) {
        validStartDate = minDate;
      }
      if (validStartDate != null && validStartDate.isAfter(maxDate)) {
        validStartDate = maxDate;
      }

      if (validEndDate != null && validEndDate.isBefore(minDate)) {
        validEndDate = minDate;
      }
      if (validEndDate != null && validEndDate.isAfter(maxDate)) {
        validEndDate = maxDate;
      }

      // Ensure end date is not before start date
      if (validStartDate != null && validEndDate != null && validEndDate.isBefore(validStartDate)) {
        validEndDate = validStartDate;
      }

      // Only set selectedRange if both dates are valid and within bounds
      DateTimeRange? selectedRange;
      if (validStartDate != null && validEndDate != null) {
        // Double-check that dates are within bounds
        if (validStartDate.isAfter(minDate) || validStartDate.isAtSameMomentAs(minDate)) {
          if (validStartDate.isBefore(maxDate) || validStartDate.isAtSameMomentAs(maxDate)) {
            if (validEndDate.isAfter(minDate) || validEndDate.isAtSameMomentAs(minDate)) {
              if (validEndDate.isBefore(maxDate) || validEndDate.isAtSameMomentAs(maxDate)) {
                selectedRange = DateTimeRange(start: validStartDate, end: validEndDate);
              }
            }
          }
        }
      }

      final themeNotifier = Provider.of<ThemeNotifier>(context, listen: false);
      final currentTheme = themeNotifier.currentTheme;

      final DateTimeRange? pickedRange = await showDialog<DateTimeRange>(
        context: context,
        barrierColor: Colors.black.withOpacity(0.6),
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              width: 350.w,
              height: 500.h,
              decoration: BoxDecoration(
                color: currentTheme.dropDownColor,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Custom Header
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: currentTheme.dialogBG,
                      border: Border.all(
                        color: currentTheme.profileBorderColor,
                        width: 2,
                      )
                    ),
                    child: Row(
                      children: [
                        // Expanded(
                        //   child: Text(
                        //     'SELECT MONTH RANGE',
                        //     style: GoogleFonts.robotoMono(
                        //       fontSize: 14.sp,
                        //       fontWeight: FontWeight.w600,
                        //       color: currentTheme.basicAdvanceTextColor,
                        //       letterSpacing: 1.0,
                        //     ),
                        //   ),
                        // ),
                        Container(child: PolygonButton(text: "SELECT RANGE", child: Container()), width: 200.w,),
                        InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.all(4.w),
                            child: Icon(
                              Icons.close,
                              color: currentTheme.basicAdvanceTextColor,
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Date Picker Content
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      child: RangeDatePicker(
                        minDate: minDate,
                        maxDate: maxDate,
                        initialDate: validStartDate ?? maxDate,
                        selectedRange: selectedRange,
                        centerLeadingDate: true,

                        // Styling
                        currentDateDecoration: BoxDecoration(
                          border: Border.all(
                            color: CommonColors.green,
                            width: 2,
                          ),
                            borderRadius: BorderRadius.circular(100.r)
                        ),
                        currentDateTextStyle: TextStyle(
                          color: CommonColors.green,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,

                        ),

                        enabledCellsDecoration: BoxDecoration(
                          color: Colors.transparent,
                            // shape: BoxShape.circle
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        enabledCellsTextStyle: TextStyle(
                          color: currentTheme.basicAdvanceTextColor,
                          fontSize: 14.sp,
                        ),

                        selectedCellsDecoration: BoxDecoration(
                          color: CommonColors.green.withOpacity(0.15),
                          // borderRadius: BorderRadius.circular(20.r),
                        ),
                        selectedCellsTextStyle: TextStyle(
                          color: currentTheme.basicAdvanceTextColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),

                        singleSelectedCellDecoration: BoxDecoration(
                          color: CommonColors.green,
                            // shape: BoxShape.circle
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        singleSelectedCellTextStyle: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),

                        daysOfTheWeekTextStyle: TextStyle(
                          color: currentTheme.gridHeadingColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),

                        disabledCellsTextStyle: TextStyle(
                          color: currentTheme.noEntriesColor,
                          fontSize: 14.sp,
                        ),

                        leadingDateTextStyle: GoogleFonts.robotoMono(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: currentTheme.basicAdvanceTextColor,
                        ),

                        slidersColor: CommonColors.green,
                        splashColor: CommonColors.green.withOpacity(0.1),
                        highlightColor: CommonColors.green.withOpacity(0.2),

                        onRangeSelected: (DateTimeRange? range) {
                          if (range != null) {
                            Navigator.of(context).pop(range);
                          }
                        },
                      ),
                    ),
                  ),

                  // Tip Text
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Text(
                      'Tip: You can select a range by tapping the start and end dates.',
                      style: TextStyle(
                        color: currentTheme.gridHeadingColor,
                        fontSize: 12.sp,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Action Buttons
                  Container(
                    padding: EdgeInsets.all(20.w),
                    child: Row(
                      children: [
                        Expanded(
                          // child: ElevatedButton(
                          //   onPressed: () => Navigator.of(context).pop(),
                          //   style: ElevatedButton.styleFrom(
                          //     backgroundColor: Colors.red.shade400,
                          //     foregroundColor: Colors.white,
                          //     elevation: 2,
                          //     padding: EdgeInsets.symmetric(vertical: 12.h),
                          //     shape: RoundedRectangleBorder(
                          //       borderRadius: BorderRadius.circular(8.r),
                          //     ),
                          //   ),
                          //   child: Text(
                          //     'CANCEL',
                          //     style: TextStyle(
                          //       fontSize: 14.sp,
                          //       fontWeight: FontWeight.w600,
                          //       letterSpacing: 0.5,
                          //     ),
                          //   ),
                          // ),
                          child: CustomButton(
                            text: 'CANCEL',
                            isEnabled: true,
                            isRed: true,
                            onPressed: () {
                              // Get the currently selected range from the picker
                              Navigator.of(context).pop(selectedRange);
                            },
                            width: 120.w,
                            fontSize: ThemeNotifier.medium.minSp,
                            dynamicWidth: true,
                          ),

                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          
                          child: CustomButton(
                            text: 'CONFIRM',
                            isEnabled: true,
                            isRed: false,
                            onPressed: () {
                              // Get the currently selected range from the picker
                              Navigator.of(context).pop(selectedRange);
                            },
                            width: 120.w,
                            fontSize: ThemeNotifier.medium.minSp,
                            dynamicWidth: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (pickedRange != null) {
        setState(() {
          startDate = pickedRange.start;
          endDate = pickedRange.end;
        });

        // Apply the date range
        await _applyDateRange();
      }
    } catch (e) {
      print('Error in date range picker: $e');
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting date range: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _applyDateRange() async {
    if (startDate != null && endDate != null) {
      // Get validated date range
      final validRange = _getValidDateRange();

      final dashboardBloc = BlocProvider.of<DashboardBloc>(context);

      bool shouldChange = await LoaderUtility.showLoader(
        context,
        dashboardBloc
            .selectDateRange(validRange.start, validRange.end)
            .then((_) => true)
            .catchError((e) {
          CustomAlert.showCustomScaffoldMessenger(
              context, "$e", AlertType.error);
          return false;
        }),
      );

      if (shouldChange) {
        // Update the displayed dates to the validated ones
        setState(() {
          startDate = validRange.start;
          endDate = validRange.end;
        });

        if (mounted) {

        }
      }
    }
  }

  /// Validates and normalizes dates to ensure they're within the valid range
  DateTimeRange _getValidDateRange() {
    final now = DateTime.now();
    final minDate = DateTime(2020, 1, 1);
    final maxDate = DateTime(now.year, now.month, now.day);

    DateTime validStart = startDate ?? minDate;
    DateTime validEnd = endDate ?? maxDate;

    // Ensure dates are within bounds
    if (validStart.isBefore(minDate)) {
      validStart = minDate;
    }
    if (validStart.isAfter(maxDate)) {
      validStart = maxDate;
    }

    if (validEnd.isBefore(minDate)) {
      validEnd = minDate;
    }
    if (validEnd.isAfter(maxDate)) {
      validEnd = maxDate;
    }

    // Ensure end date is not before start date
    if (validEnd.isBefore(validStart)) {
      validEnd = validStart;
    }

    return DateTimeRange(start: validStart, end: validEnd);
  }
}