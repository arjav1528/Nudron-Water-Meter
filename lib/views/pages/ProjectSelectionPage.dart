import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardState.dart';
import 'package:water_metering/theme/theme2.dart';
import 'package:water_metering/utils/loader.dart';
import 'package:water_metering/views/widgets/containers/customButton.dart';
import 'package:water_metering/views/widgets/containers/CustomDropDown.dart';
import 'package:water_metering/utils/alert_message.dart';
import 'package:water_metering/utils/new_loader.dart';
import 'package:water_metering/view_model/loginPostRequests.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/views/widgets/containers/DialogHeader.dart'; // <-- Add this import for minSp extension



class ProjectSelectionPage extends StatefulWidget {
  const ProjectSelectionPage({super.key});

  @override
  State<ProjectSelectionPage> createState() => _ProjectSelectionPageState();
}

class _ProjectSelectionPageState extends State<ProjectSelectionPage> {
  String? selectedProject;
  TextEditingController activationCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final dashboardBloc = BlocProvider.of<DashboardBloc>(context, listen: false);
    selectedProject = dashboardBloc.currentFilters.isNotEmpty
        ? dashboardBloc.currentFilters.first
        : null;
        
    // If we already have a selected project, ensure trends data is loaded
    if (selectedProject != null) {
      dashboardBloc.loadTrendsData(selectedProject);
    }
  }

  void _onProjectChanged(String? value) async {
    if (value == null) return;

    final dashboardBloc = BlocProvider.of<DashboardBloc>(context, listen: false);

    try {
      await LoaderUtility.showLoader(
        context,
        () async {
          // First, select the project and update filters
          var filterData = await dashboardBloc.selectProject(dashboardBloc.projects.indexOf(value));
          if (filterData != null) {
            // Update filters and state
            await dashboardBloc.updateSelectedFilters([value], filterData);
            
            setState(() {
              selectedProject = value;
            });

            // Load trends data but don't navigate
            await dashboardBloc.loadTrendsData(value);
            
            // Emit refresh without navigation
            dashboardBloc.emit(RefreshDashboard());
          }
        }(),
      );
    } catch (e) {
      CustomAlert.showCustomScaffoldMessenger(
        context, 
        "Error selecting project: ${e.toString()}", 
        AlertType.error
      );
    }
  }

  // Add a separate method for dashboard button navigation
  void _navigateToDashboard() async {
    final dashboardBloc = BlocProvider.of<DashboardBloc>(context, listen: false);
    
    if (selectedProject == null && (dashboardBloc.currentFilters.isEmpty ||
        dashboardBloc.currentFilters.first == null)) {
      CustomAlert.showCustomScaffoldMessenger(
          context, "Please select a project", AlertType.error);
      return;
    }
    
    // Switch to trends tab and emit navigation event
    dashboardBloc.switchBottomNavPos(1);
    dashboardBloc.emit(ChangeDashBoardNav());
  }

  void _showAddProjectDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Provider.of<ThemeNotifier>(context).currentTheme.dialogBG,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: Provider.of<ThemeNotifier>(context).currentTheme.profileBorderColor,
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(right: 12.w, bottom: 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 1.w, top: 1.h),
                      child: PolygonContainer(text: "ADD PROJECT"),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      color: Provider.of<ThemeNotifier>(context).currentTheme.iconColor,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.only(left: 24.w,right: 12.w),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Provider.of<ThemeNotifier>(context).currentTheme.profileBorderColor,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Provider.of<ThemeNotifier>(context).currentTheme.shadowColor,
                          blurRadius: 1.r,
                          offset: Offset(3.w, 4.h),
                        ),
                      ],
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: TextField(
                      controller: activationCodeController,
                      decoration: InputDecoration(
                        hintText: "Enter Activation Code",
                        hintStyle: TextStyle(
                          color: Provider.of<ThemeNotifier>(context).currentTheme.textfieldHintColor,
                          fontFamily: GoogleFonts.robotoMono().fontFamily,
                        ),
                        filled: true,
                        fillColor: Provider.of<ThemeNotifier>(context).currentTheme.textFieldFillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(
                            color: Provider.of<ThemeNotifier>(context).currentTheme.profileBorderColor,
                          ),
                        ),
                      ),
                      style: TextStyle(
                        color: Provider.of<ThemeNotifier>(context).currentTheme.textfieldTextColor,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    CustomButton(
                      text: "CANCEL",
                      isRed: true,
                      onPressed: () {
                        activationCodeController.clear();
                        Navigator.of(context).pop();
                      },
                    ),
                    CustomButton(
                      text: "ADD",
                      onPressed: () async {
                        FocusScope.of(context).unfocus();
                        if (activationCodeController.text.isEmpty) {
                          CustomAlert.showCustomScaffoldMessenger(
                              context, "Activation code cannot be empty", AlertType.error);
                          return;
                        }
                        try {
                          var result = await LoaderUtility.showLoader(
                            context,
                            LoginPostRequests.addProject(activationCodeController.text),
                          );
                          BlocProvider.of<DashboardBloc>(context, listen: false).checkAndAddProject(result);
                          activationCodeController.clear();
                          Navigator.of(context).pop();
                          setState(() {}); // Refresh project list
                        } catch (e) {
                          CustomAlert.showCustomScaffoldMessenger(
                              context, e.toString(), AlertType.error);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashboardBloc = BlocProvider.of<DashboardBloc>(context);
    final theme = Provider.of<ThemeNotifier>(context).currentTheme;
    final projects = dashboardBloc.projects;

    if (projects.isEmpty) {
      // Show loader while projects are being fetched
      return const CustomLoader();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 6.h,
          color: Color(0xFF14414e),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset('assets/icons/project.svg',
                        color: Color(0xFF14414e),
                        height: 40.h,
    
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        "SELECT PROJECT",
                        style: GoogleFonts.robotoMono(
                          fontSize: ThemeNotifier.large,
                          fontWeight: FontWeight.bold,
                          color: theme.basicAdvanceTextColor,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: _showAddProjectDialog,
                    icon: Icon(
                      Icons.add,
                      color: theme.basicAdvanceTextColor,
                    ),
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(Colors.transparent),
                      shape: MaterialStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(
                            color: (Provider.of<ThemeNotifier>(context).currentTheme.profileBorderColor), // Border color
                            width: 2, // Border width
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: 24.h),
              CustomDropdownButton2(
                fieldName: "PROJECT",
                value: dashboardBloc.currentFilters.isNotEmpty
                    ? dashboardBloc.currentFilters.first
                    : null,
                items: projects,
                onChanged: (value) {
                  _onProjectChanged(value);
                },
                width1: 400.w,
                width2: 360.w,
                fieldNameVisible: false,
              ),
              SizedBox(height: 460.h),
              CustomButton(
                text: "DASHBOARD",
                onPressed: _navigateToDashboard,
              ),
              
            ],
          ),
        ),
        Spacer(),
        Container(
          height: 3.h,
          color: Color(0xFF14414e),
        )
      ],
    );
  }
}
