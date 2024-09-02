import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../../theme/theme2.dart';
import '../../../utils/alert_message.dart';
import '../../../utils/new_loader.dart';

class CustomMonthDropdown extends StatefulWidget {
  const CustomMonthDropdown({super.key});

  @override
  _CustomMonthDropdownState createState() => _CustomMonthDropdownState();
}

class _CustomMonthDropdownState extends State<CustomMonthDropdown>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isDropdownOpen = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String selectedMonth = '';

  @override
  void initState() {
    super.initState();
    final dashboardBloc = BlocProvider.of<DashboardBloc>(context);
    selectedMonth = dashboardBloc.selectedMonth.toString();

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
          splashFactory: InkRipple.splashFactory,
          splashColor: Provider.of<ThemeNotifier>(context, listen: false)
              .currentTheme
              .splashColor,
          child: CompositedTransformTarget(
            link: _layerLink,
            child: Container(
              decoration: BoxDecoration(
                  border: Border(
                left: BorderSide(
                  color: CommonColors.green,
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
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        BlocProvider.of<DashboardBloc>(context)
                            .convertMonthNumberToText(selectedMonth).toUpperCase(),
                        style: GoogleFonts.robotoMono(
                          fontSize: ThemeNotifier.small.minSp,
                          // fontWeight: FontWeight.w500,
                          color: Provider.of<ThemeNotifier>(context)
                              .currentTheme
                              .basicAdvanceTextColor,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .basicAdvanceTextColor,
                      size: 30.minSp,
                    ),
                  ],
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
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context2) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeDropdown,
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
          Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height+3.minSp ),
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
                    child: DropdownContent(
                      onMonthSelected: _onMonthSelected,
                      context: context,
                      onClose: _closeDropdown,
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

  void _onMonthSelected(String? newValue) async {
    if (newValue != null && newValue != selectedMonth) {
      final dashboardBloc = BlocProvider.of<DashboardBloc>(context);
      int? monthNumber = int.tryParse(newValue);
      if (monthNumber == null) {
        return;
      }

      bool shouldChange = await LoaderUtility.showLoader(
        context,
        dashboardBloc
            .selectMonth(monthNumber)
            .then((_) => true)
            .catchError((e) {
          CustomAlert.showCustomScaffoldMessenger(
              context, "$e", AlertType.error);
          return false;
        }),
      );
      if (shouldChange) {
        setState(() {
          selectedMonth = newValue;
        });
      }
      _closeDropdown();
    }
  }
}

class DropdownContent extends StatelessWidget {
  final Function(String?) onMonthSelected;
  final BuildContext context;
  final VoidCallback onClose;

  const DropdownContent({
    super.key,
    required this.onMonthSelected,
    required this.context,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final dashboardBloc = BlocProvider.of<DashboardBloc>(this.context);
    final months = dashboardBloc.getMonthNumbers();

    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      // Remove any default padding
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Two columns
        mainAxisSpacing: 0, // Space between rows
        crossAxisSpacing: 0, // Space between columns
        childAspectRatio: 3, // Adjust to make tiles more rectangular
      ),
      itemCount: months.length,
      itemBuilder: (context, index) {
        final month = months[index];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onMonthSelected(month),
            splashFactory: InkRipple.splashFactory,
            splashColor: Provider.of<ThemeNotifier>(context, listen: false)
                .currentTheme
                .splashColor,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Provider.of<ThemeNotifier>(context)
                        .currentTheme
                        .gridLineColor,
                    width: 3.minSp,
                  ),
                  right: index % 2 == 0
                      ? BorderSide(
                          color: Provider.of<ThemeNotifier>(context)
                              .currentTheme
                              .gridLineColor,
                          width: 3.minSp,
                        )
                      : BorderSide.none,
                ),
              ),
              child: Center(
                child: Text(
                  dashboardBloc.convertMonthNumberToText(month),
                  style: GoogleFonts.roboto(
                    fontSize: ThemeNotifier.large.minSp,
                    fontWeight: FontWeight.w500,
                    color: Provider.of<ThemeNotifier>(context)
                        .currentTheme
                        .basicAdvanceTextColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
