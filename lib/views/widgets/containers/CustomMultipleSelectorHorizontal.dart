import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_breadcrumb/flutter_breadcrumb.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../../model/filterAndSummaryForProject.dart';
import '../../../theme/theme2.dart';
import '../../../utils/alert_message.dart';
import '../../../utils/new_loader.dart';
import 'CustomDropDown.dart';
import 'customButton.dart';

class CustomMultipleSelectorHorizontal extends StatefulWidget {
  const CustomMultipleSelectorHorizontal({super.key});

  @override
  _CustomMultipleSelectorHorizontalState createState() =>
      _CustomMultipleSelectorHorizontalState();
}

class _CustomMultipleSelectorHorizontalState
    extends State<CustomMultipleSelectorHorizontal>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isDropdownOpen = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        color: Provider.of<ThemeNotifier>(context).currentTheme.dropDownColor,
        child: InkWell(
          onTap: _toggleDropdown,
          child: Container(
            decoration: BoxDecoration(border: Border()
                // borderRadius: BorderRadius.circular(8),
                // boxShadow: const [
                //   BoxShadow(
                //     color: CommonColors.yellow,
                //     blurRadius: 5,
                //     offset: Offset(0, 2),
                //   ),
                // ],
                ),
            child: CompositedTransformTarget(
              link: _layerLink,
              child: Container(
                decoration: BoxDecoration(
                    border: Border(
                  left: BorderSide(
                    color: CommonColors.yellow,
                    width: 12.minSp,
                  ),
                )
                    // borderRadius: BorderRadius.circular(8),
                    // boxShadow: const [
                    //   BoxShadow(
                    //     color: CommonColors.yellow,
                    //     blurRadius: 5,
                    //     offset: Offset(0, 2),
                    //   ),
                    // ],
                    ),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                  child: Container(
                    color: Colors.transparent,
                    child: Row(
                      children: [
                        // Container(
                        //   width: 12.minSp,
                        //
                        //   color: CommonColors.yellow,
                        // ),
                        Expanded(
                          child: BreadCrumb(
                            items: _buildBreadcrumbItems(context,
                                BlocProvider.of<DashboardBloc>(context)),
                            divider: Icon(
                              Icons.chevron_right,
                              color: Provider.of<ThemeNotifier>(context)
                                  .currentTheme
                                  .basicAdvanceTextColor,
                            ),
                            overflow: const WrapOverflow(
                              keepLastDivider: false,
                              direction: Axis.horizontal,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_drop_down,
                          color: Provider.of<ThemeNotifier>(context)
                              .currentTheme
                              .basicAdvanceTextColor,
                          size: 30.minSp,
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final overlay = Overlay.of(context);
    _overlayEntry = _createOverlayEntry();
    overlay.insert(_overlayEntry!);
    _animationController.forward();
    setState(() {
      _isDropdownOpen = true;
    });
  }

  void _closeDropdown() {
    _animationController.reverse().then((_) {
      _overlayEntry?.remove();
      setState(() {
        _isDropdownOpen = false;
      });
    });
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context2) => Stack(
        children: [
          // This Positioned.fill widget will intercept taps outside of the dropdown
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeDropdown,
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: Colors.transparent, // This makes the container invisible
              ),
            ),
          ),
          // This Positioned widget will hold your dropdown content
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 3.minSp),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Material(
                  elevation: 4,
                  // borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: 100.h,
                      maxHeight: MediaQuery.of(context).size.height * 0.7,
                    ),
                    decoration: BoxDecoration(
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .dropDownColor,
                      // borderRadius: BorderRadius.circular(8),
                    ),
                    child: GestureDetector(
                      onTap: () {},
                      child: DropdownContent(
                        context: context,
                        onProjectSelected: (project, filters) {
                          // Handle selection
                        },
                        onClose: _closeDropdown,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<BreadCrumbItem> _buildBreadcrumbItems(
      BuildContext context, DashboardBloc dashboardBloc) {
    List<BreadCrumbItem> breadcrumbItems = [];

    final selectedFilters = dashboardBloc.currentFilters;
    if (selectedFilters.isEmpty) {
      breadcrumbItems.add(
        BreadCrumbItem(
          content: Text(
            "SELECT PROJECT",
            style: GoogleFonts.robotoMono(
              fontSize: ThemeNotifier.small.minSp,
              color: Provider.of<ThemeNotifier>(context)
                  .currentTheme
                  .basicAdvanceTextColor,
              // fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
    for (int index = 0; index < selectedFilters.length; index++) {
      breadcrumbItems.add(
        BreadCrumbItem(
          content: Text(
            selectedFilters[index].toUpperCase(),
            style: GoogleFonts.robotoMono(
              fontSize: ThemeNotifier.small.minSp,
              color: Provider.of<ThemeNotifier>(context)
                  .currentTheme
                  .basicAdvanceTextColor,
              // fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return breadcrumbItems;
  }
}

class DropdownContent extends StatefulWidget {
  final Function(String?, List<String?>) onProjectSelected;
  final VoidCallback onClose;
  final BuildContext context;

  const DropdownContent({
    super.key,
    required this.onProjectSelected,
    required this.onClose,
    required this.context,
  });

  @override
  _DropdownContentState createState() => _DropdownContentState();
}

class _DropdownContentState extends State<DropdownContent> {
  List<String?> selectedFilters = [];
  List<String> levels = [];
  FilterAndSummaryForProject? filterData;

  late DashboardBloc dashboardBloc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize the dashboardBloc here
    dashboardBloc = BlocProvider.of<DashboardBloc>(widget.context);

    // Initialize data
    _initializeData();
  }

  void _initializeData() {
    levels = ['Project', ...?dashboardBloc.filterData?.levels];
    selectedFilters = List.filled(levels.length, null);
    selectedFilters[0] = dashboardBloc.currentFilters.firstOrNull;
    for (int i = 1; i < levels.length; i++) {
      selectedFilters[i] = dashboardBloc.currentFilters.elementAtOrNull(i);
    }
    filterData = dashboardBloc.filterData;
  }

  @override
  Widget build(BuildContext context) {
    final projects = dashboardBloc.projects;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 12.h),
        for (int index = 0; index < levels.length; index++)
          Builder(
            builder: (context) {
              var items = _getItemsForLevel(index, projects);
              if(kDebugMode) {
                print("Items for level $index: $items");
              }
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: CustomDropdownButton2(
                  fieldName: levels[index],
                  value: selectedFilters[index],
                  items: items,
                  onChanged: (value) => _onFilterChanged(index, value),
                ),
              );
            }
          ),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CustomButton(
              text: 'CANCEL',
              isRed: true,
              onPressed: widget.onClose,
            ),
            SizedBox(width: 20.w),
            CustomButton(
              text: 'CONFIRM',
              onPressed: _onConfirm,
            ),
          ],
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  void _onFilterChanged(int index, String? value) async {
    // Update the selected filters synchronously

    // If the first filter (project) changes, load the new project data asynchronously
    if (index == 0) {
      if(kDebugMode) {
        print("Selected project: $value, index: $index");
      }
      try {
        // Show loader while fetching new data
        filterData = await LoaderUtility.showLoader(
          context,
          dashboardBloc.selectProject(dashboardBloc.projects.indexOf(value!)),
        );

        // Once the data is loaded, update the levels and reset the filters
        setState(() {
          levels = ['Project', ...?filterData?.levels];
          selectedFilters = [value, ...List.filled(levels.length - 1, null)];
        });
        if(kDebugMode) {
          print("New levels and selected filters: $levels, $selectedFilters");
        }
      } catch (e) {
        // Handle errors
        CustomAlert.showCustomScaffoldMessenger(
          context,
          e.toString(),
          AlertType.error,
        );
      }
    } else {
      if(kDebugMode) {
        print("index not zero Selected filter: $value, index: $index");
      }
      if (value == "-") {
        value = null;
      }
      setState(() {
        selectedFilters[index] = value;

        // Clear subsequent filters
        for (int i = index + 1; i < selectedFilters.length; i++) {
          selectedFilters[i] = null;
        }
      });
    }
  }

  void _onConfirm() {
    widget.onProjectSelected(selectedFilters.first, selectedFilters);
    LoaderUtility.showLoader(
      context,
      dashboardBloc.updateSelectedFilters(selectedFilters, filterData),
    ).then((value) {
      widget.onClose();
    }).catchError((e) {
      CustomAlert.showCustomScaffoldMessenger(
        context,
        e.toString(),
        AlertType.error,
      );
      throw e;
      widget.onClose();
    });
  }

  List<String> _getItemsForLevel(int level, List<String> projects) {
    if (level == 0) {
      return projects;
    } else {
      var items = _getFilterItems(level);
      if(kDebugMode) {
        print("get filter Items: $items");
      }
      if (items.isNotEmpty) {
        items = ["-", ...items];
      }
      return items;
    }
  }

  List<String> _getFilterItems(int level) {
    if (selectedFilters[0] == null || filterData == null) {
      return [];
    }

    dynamic currentLevel = filterData!.nestedLevels;

    if (currentLevel == null || level > filterData!.levels.length) {
      return [];
    }

    for (int i = 1; i < level; i++) {
      // Start loop from 1 since we already handled level 0
      var selectedValue = selectedFilters[i];
      if (selectedValue != null && currentLevel != null) {
        currentLevel = currentLevel[selectedValue];
      } else {
        return []; // If selected value is null or invalid, return an empty list
      }
    }

    if (currentLevel is List) {
      return currentLevel.cast<String>();
    }

    if (currentLevel is Map<dynamic, dynamic>) {
      return currentLevel.keys.toList().cast<String>();
    }

    return [];
  }
}

class CustomMultipleSelectorHorizontal2 extends StatefulWidget {
  const CustomMultipleSelectorHorizontal2({super.key});

  @override
  State<CustomMultipleSelectorHorizontal2> createState() =>
      _CustomMultipleSelectorHorizontal2State();
}

class _CustomMultipleSelectorHorizontal2State
    extends State<CustomMultipleSelectorHorizontal2> {


  @override
  Widget build(BuildContext context) {


    return Material(
      color: Provider.of<ThemeNotifier>(context).currentTheme.bgColor,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: CommonColors.yellow,
              width: 12, // Use static width here
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          child: Container(
            color: Colors.transparent,
            child: Row(
              children: [
                Expanded(
                  child: BreadCrumb(
                    items: _buildBreadcrumbItems(
                        context, BlocProvider.of<DashboardBloc>(context)),
                    divider: Icon(
                      Icons.chevron_right,
                      color: Provider.of<ThemeNotifier>(context).currentTheme.basicAdvanceTextColor,
                    ),
                    overflow: const WrapOverflow(
                      keepLastDivider: false,
                      direction: Axis.horizontal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Mocking the breadcrumb items
  List<BreadCrumbItem> _buildBreadcrumbItems(
      BuildContext context, DashboardBloc dashboardBloc) {
    List<BreadCrumbItem> breadcrumbItems = [];

    final selectedFilters = dashboardBloc.currentFilters;

    // Simple check to populate breadcrumbs
    if (selectedFilters.isEmpty) {
      breadcrumbItems.add(
        BreadCrumbItem(
          content: Text(
            "SELECT PROJECT",
            style: TextStyle(
              fontSize: 12, // Adjust font size as needed
              color: Provider.of<ThemeNotifier>(context)
                  .currentTheme
                  .basicAdvanceTextColor,
            ),
          ),
        ),
      );
    } else {
      for (var filter in selectedFilters) {
        breadcrumbItems.add(
          BreadCrumbItem(
            content: Text(
              filter.toUpperCase(),
              style: TextStyle(
                fontSize: 12, // Adjust font size as needed
                color: Provider.of<ThemeNotifier>(context)
                    .currentTheme
                    .basicAdvanceTextColor,
              ),
            ),
          ),
        );
      }
    }

    return breadcrumbItems;
  }
}
