import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../theme/theme2.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../../theme/theme2.dart';

class CustomDropDown extends StatefulWidget {
  CustomDropDown({
    Key? key,
    required this.onChanged,
    required this.fieldName,
    required this.defaultValue,
    required this.values,
    this.width1 = 80,
    this.width2 = 150,
  }) : super(key: key);
  Function onChanged;
  String fieldName;
  String defaultValue;
  List<dynamic> values;
  double width1;
  double width2;

  @override
  State<CustomDropDown> createState() => _CustomDropDownState();
}

class _CustomDropDownState extends State<CustomDropDown> {
  String? selectedValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 50.91.h,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/basic_advance.png"),
              fit: BoxFit.fill,
            ),
          ),
          child: Container(
            height: 50.91.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 10.w,
                ),
                Container(
                  // color: Colors.blue,
                  width: widget.width1.w,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      // widget.allValues[index][0],
                      widget.fieldName,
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
                  width: 10.w,
                ),

                //add a vertical line
                Container(
                  height: 50.91.h,
                  width: 1.w,
                  color: CommonColors.blue,
                ),
                // SizedBox(width: 16.w),
                DropdownButtonHideUnderline(
                  child: DropdownButton2<dynamic>(
                    isDense: true,
                    enableFeedback: false,
                    buttonSplashColor: Colors.transparent,
                    // focusColor:Colors.green,
                    buttonPadding: EdgeInsets.zero,
                    dropdownPadding: EdgeInsets.symmetric(vertical: 0.h),
                    itemHeight: 40.h,
                    iconSize: 30.minSp,
                    itemPadding: EdgeInsets.zero,
                    dropdownMaxHeight: 200.h,
                    dropdownWidth: widget.width2.w + 30.minSp,
                    buttonWidth: widget.width2.w + 30.minSp,
                    dropdownDecoration: BoxDecoration(
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .dropDownColor,
                      border: Border(
                        left: BorderSide(
                          color: CommonColors.blue,
                          width: 1.w,
                        ),
                        right: BorderSide(
                          color: CommonColors.blue,
                          width: 1.w,
                        ),
                        bottom: BorderSide(
                          color: CommonColors.blue,
                          width: 1.w,
                        ),
                        // No top border defined
                      ),
                    ),
                    // dropdownDecoration: BoxDecoration(
                    //   color: Provider.of<ThemeNotifier>(context)
                    //       .currentTheme
                    //       .dropDownColor,
                    //   border: Border(
                    //     left: BorderSide(
                    //       color: CommonColors.blue,
                    //       width: 1.w,
                    //     ),
                    //     right: BorderSide(
                    //       color: CommonColors.blue,
                    //       width: 1.w,
                    //     ),
                    //     bottom: BorderSide(
                    //       color: CommonColors.blue,
                    //       width: 1.w,
                    //     ),
                    //     // No top border defined
                    //   ),
                    // ),

                    // dropdownElevation: 0,
                    customButton: Container(
                      // color: Colors.blue,
                      width: widget.width2.w + 30.minSp,
                      height: 40.h,
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            // color: Colors.green,
                            width: (widget.width2 - 1).w,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Padding(
                                padding: EdgeInsets.only(left: 8.w),
                                child: Text(
                                  // selectedValue[widget
                                  //     .allValues[
                                  // index][0]] ??
                                  //     "Assignment",
                                  selectedValue ?? widget.defaultValue,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.robotoMono(
                                    fontSize: ThemeNotifier.small.minSp,
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .basicAdvanceTextColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            // color: Colors.pink,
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

                    value: selectedValue,
                    items: widget.values
                        .asMap()
                        .entries
                        .map<DropdownMenuItem<dynamic>>((entry) {
                      int index = entry.key;
                      dynamic value = entry.value;

                      // Alternate colors
                      // Color itemColor = index.isOdd
                      //     ? Provider.of<ThemeNotifier>(context)
                      //         .currentTheme
                      //         .onSecondaryContainer
                      //     : Provider.of<ThemeNotifier>(context)
                      //         .currentTheme
                      //         .primaryContainer;

                      return DropdownMenuItem<dynamic>(
                        value: value.toString(),
                        child: Column(
                          children: [
                            Container(
                              width: widget.width2.w + 30.minSp,
                              height: 39.5.h,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .primaryContainer,
                              // Set the alternating color here
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 8.h),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Text(
                                  value.toString(),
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
                            )
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (dynamic newValue) {
                      widget.onChanged(newValue);
                      setState(() {
                        selectedValue = newValue.toString();
                      });
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CustomDropdownButton2 extends StatefulWidget {
  final String fieldName;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final double width1;
  final double width2;

  const CustomDropdownButton2({
    Key? key,
    required this.fieldName,
    required this.value,
    required this.items,
    required this.onChanged,
    this.width1 = 80,
    this.width2 = 150,
  }) : super(key: key);

  @override
  _CustomDropdownButton2State createState() => _CustomDropdownButton2State();
}

class _CustomDropdownButton2State extends State<CustomDropdownButton2> {
  bool _isOpen = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  String? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant CustomDropdownButton2 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value || widget.items != oldWidget.items) {
      setState(() {
        selectedValue = widget.value;
      });
    }
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final overlay = Overlay.of(context)!;
    _overlayEntry = _createOverlayEntry();
    overlay.insert(_overlayEntry!);
    setState(() {
      _isOpen = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    setState(() {
      _isOpen = false;
    });
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height),
          child: Material(
            elevation: 4,
            // borderRadius: BorderRadius.circular(8),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: 200.h,
              ),
              decoration: BoxDecoration(
                color: Provider.of<ThemeNotifier>(context)
                    .currentTheme
                    .dropDownColor,
                // borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: CommonColors.blue,
                  width: 1.w,
                ),
              ),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: widget.items.map((item) {
                  return Column(
                    children: [
                      ListTile(
                        title: Text(
                          item,
                          style: GoogleFonts.robotoMono(
                            fontSize: ThemeNotifier.small.minSp,
                            color: Provider.of<ThemeNotifier>(context)
                                .currentTheme
                                .basicAdvanceTextColor,
                          ),
                        ),
                        onTap: () {
                          widget.onChanged(item);
                          setState(() {
                            selectedValue = item;
                          });
                          _closeDropdown();
                        },
                      ),
                      Divider(
                        height: 0.5.h,
                        color: CommonColors.blue,
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleDropdown,
      child: CompositedTransformTarget(
        link: _layerLink,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 50.91.h,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/basic_advance.png"),
                  fit: BoxFit.fill,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(width: 10.w),
                  Container(
                    width: widget.width1.w,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        widget.fieldName,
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
                  Container(width: 10.w),
                  Container(
                    height: 50.91.h,
                    width: 1.w,
                    color: CommonColors.blue,
                  ),
                  GestureDetector(
                    onTap: _toggleDropdown,
                    child: Container(
                      width: widget.width2.w + 30.minSp,
                      height: 40.h,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Text(
                                selectedValue ?? '-',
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
                          Icon(
                            _isOpen
                                ? Icons.arrow_drop_up
                                : Icons.arrow_drop_down,
                            size: 30.minSp,
                            color: Provider.of<ThemeNotifier>(context)
                                .currentTheme
                                .basicAdvanceTextColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
