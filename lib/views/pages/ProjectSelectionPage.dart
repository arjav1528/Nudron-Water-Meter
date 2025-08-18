import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:water_metering/bloc/dashboardBloc/dashboardBloc.dart';
import 'package:water_metering/theme/theme2.dart';
import 'package:water_metering/utils/loader.dart';
import 'package:water_metering/views/widgets/containers/customButton.dart';
import 'package:water_metering/views/widgets/containers/CustomDropDown.dart';
import 'package:water_metering/utils/alert_message.dart';
import 'package:water_metering/utils/new_loader.dart';
import 'package:water_metering/view_model/loginPostRequests.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/views/widgets/containers/titleWidget.dart'; // <-- Add this import for minSp extension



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
    selectedProject = null;
  }

  void _onProjectChanged(String? value) async {
    if (value == null) return;

    await LoaderUtility.showLoader(
      context,
      () async {
        setState(() {
          selectedProject = value;
        });
        final dashboardBloc = BlocProvider.of<DashboardBloc>(context, listen: false);
        var filterData = await dashboardBloc.selectProject(dashboardBloc.projects.indexOf(value));
        await dashboardBloc.updateSelectedFilters([value], filterData);
      }(),
    );
  }

  void _showAddProjectDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Provider.of<ThemeNotifier>(context).currentTheme.dialogBG,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
            side: BorderSide(
              color: Provider.of<ThemeNotifier>(context).currentTheme.profileBorderColor,
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(right: 24.w, bottom: 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PolygonButton(text: "ADD PROJECT", child: Container()),
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.only(left: 24.w),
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
                        borderRadius: BorderRadius.circular(8),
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

    return Container(
      color: theme.bgColor,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "SELECT PROJECT",
                  style: GoogleFonts.robotoMono(
                    fontSize: ThemeNotifier.medium.minSp,
                    fontWeight: FontWeight.bold,
                    color: theme.basicAdvanceTextColor,
                  ),
                ),
                IconButton(
                  onPressed: _showAddProjectDialog,
                  icon: Icon(
                    Icons.add,
                    color: theme.basicAdvanceTextColor,
                  ),
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(
                      Provider.of<ThemeNotifier>(context).isDark
                          ? Colors.black
                          : Colors.white,
                    ),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        side: BorderSide(
                          color: theme.basicAdvanceTextColor, // Border color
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
              value: selectedProject,
              items: projects,
              onChanged: _onProjectChanged,
            ),
            SizedBox(height: 24.h),
            
          ],
        ),
      ),
    );
  }
}
