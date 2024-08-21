import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:water_metering/view_model/data_post_requests.dart';

import '../../model/filterAndSummaryForProject.dart';
import '../../model/userInfo.dart';

import '../../view_model/loginPostRequests.dart';
import 'dashboardEvent.dart';
import 'dashboardState.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  UserInfo userInfo = const UserInfo(
    id: "1234",
    name: "Fake name",
    email: "fakeemail@gmail.com",
    emailVerified: false,
    phone: "+919999999999",
    phoneVerified: false,
  );

  List<String> projects = [];
  FilterAndSummaryForProject? filterData;
  var trendsData;
  var summaryData;

  List<String> currentFilters = [];

  getFiltersAndSummaryForProject(String project) async {
    filterData = FilterAndSummaryForProject(
        data: await DataPostRequests.getFilters(
            project: "$project>Water Metering"));
  }

  updateSelectedFilters(List<String?> filters) {
    currentFilters.clear();
    for(var filter in filters){
      if(filter != null){
        currentFilters.add(filter);
      }
    }
  }

  selectProject(int selectedIndex) async {
    if (selectedIndex < projects.length && selectedIndex >= 0) {
      if (projects[selectedIndex] == currentFilters.firstOrNull) {
        return;
      }
      await getFiltersAndSummaryForProject(projects[selectedIndex]);
      currentFilters.clear();
      currentFilters.add(projects[selectedIndex]);
      trendsData?.clear();
      summaryData?.clear();
      emit(RefreshDashboard());
    }
  }

  initUserInfo() async {
    print("Init called");
    try {
      Map<dynamic, dynamic> json = await LoginPostRequests.tokenCheck();
      this.projects.clear();
      var projects = json["projects"];
      for (var project in projects) {
        if (project["project"] != null &&
            project["project"].toString().endsWith("Water Metering")) {
          //remove >Water Metering from the project name
          this.projects.add(project["project"].toString().substring(0, project["project"].toString().length - 15));
        }
      }
      userInfo = UserInfo.fromJson(json["profile"]);
      String mfa = json["profile"]["multiFactor"] ?? '0';
      await LoginPostRequests.twoFAToggleVal(mfa == 'app' || mfa == 'sms');
    } catch (e) {
      throw ("Error in getting user info $e");
    }
  }

  updateProfile() async {
    await initUserInfo();
    emit(UserInfoUpdate());
  }

  switchBottomNavPos(int index) {
    if (bottomNavPos == index) {
      return;
    }
    bottomNavPos = index;
    emit(ChangeDashBoardNav());
  }

  int bottomNavPos = 0;

  refreshDashboard() {
    if (state is RefreshDashboard) {
      emit(RefreshDashboard2());
    } else {
      emit(RefreshDashboard());
    }
  }

  loadInitialData() async {
    try {
      await initUserInfo();
      LoginPostRequests.refreshListeners();
      refreshDashboard();
    } catch (e) {
      if (kDebugMode) {
        print("Error in loading initial data");

        print(e);
      }
      emit(DashboardPageError(message: e.toString()));
    }
  }

  DashboardBloc() : super(DashboardPageInitial()) {
    loadInitialData();
  }
}
