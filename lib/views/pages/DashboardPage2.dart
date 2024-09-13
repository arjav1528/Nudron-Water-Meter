import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/views/dashboards/SummaryTable.dart';
import 'package:water_metering/views/widgets/drawers/profile/ProfileDrawer.dart';

import '../../bloc/dashboardBloc/dashboardState.dart';
import '../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../changeNotifiers/NudronChangeNotifiers.dart';
import '../../theme/theme2.dart';
import '../../utils/alert_message.dart';
import '../../utils/loader.dart';
import '../../utils/new_loader.dart';
import '../dashboards/TrendsChartCombined.dart';
import '../widgets/containers/CustomAppBar.dart';
import '../widgets/containers/customButton.dart';
import '../widgets/drawers/customDrawer.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int drawerIndex = 0;

  List<String> drawerName = ["PROFILE", "Settings"];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // switchLeftTab(int index) {
  //   if (currentPositionOfLeftCarousel == index) {
  //     return;
  //   }
  //   currentPositionOfLeftCarousel = index;
  // }

  // List<List<Widget>> a = [
  //   [
  //     const BillingDataGrid(),
  //     BillingHistoryDataGrid(),
  //     const ChartView(key: Key("billing"))
  //   ],
  //   [
  //     DeviceDataGrid(),
  //     DeviceHistoryDataGrid(),
  //     const ChartView(key: Key("device"))
  //   ],
  // ];
  List<IconData> icons = [
    Icons.trending_up_sharp,
    Icons.summarize_outlined,
    Icons.person_outline_rounded,
  ];

  List<Color> selectedColor = [
    const Color(0xFFDFAC46),
    CommonColors.green,
    CommonColors.blue2
  ];

  List<String> bottomNavTabs = ['trends', 'summary', 'profile'];

  @override
  Widget build(BuildContext context) {
    void choiceAction(dynamic choice) async {
      print(choice);
      // put comments as to what each choice does
      if (choice == 1) {
        //logout
        await NudronRandomStuff.logout();
      } else {
        Future.delayed(const Duration(milliseconds: 10), () {
          FocusScope.of(context).unfocus();
        });

        Navigator.push(
          _scaffoldKey.currentContext!,
          MaterialPageRoute(
            builder: (context) =>
                BlocProvider.value(
                  value:
                  BlocProvider.of<DashboardBloc>(_scaffoldKey.currentContext!),
                  child: DrawerWithAlert(
                    drawerIndex: choice,
                    drawerName: drawerName,
                  ),
                ),
          ),
        );
      }
    }

    List<Widget> list = [
      TrendsChartCombined(key: UniqueKey()),
      SummaryTable(key: UniqueKey()),
      ProfileDrawer()
      //trends and summary
      // ReadCombined(),
      // WriteTab(),
      // CalibratePage(),
      // ActionsPage()
    ];
    double width = MediaQuery
        .of(context)
        .size
        .width;
    return MultiProvider(
      providers: [
        BlocProvider(create: (context) => DashboardBloc()),
      ],
      child: SafeArea(
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: BlocBuilder<DashboardBloc, DashboardState>(
              buildWhen: (previous, current) {
                if ((current is DashboardPageError ||
                    current is DashboardPageLoaded) &&
                    current != previous) {
                  return true;
                }
                return false;
              }, builder: (context, state) {
            if (state is DashboardPageLoaded) {
              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  bottomNavigationBar: BottomAppBar(
                    height: 67.h,
                    padding: const EdgeInsets.all(0),
                    color: Provider
                        .of<ThemeNotifier>(context)
                        .currentTheme
                        .bottomNavColor,
                    child: Row(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(
                          bottomNavTabs.length,
                              (index) =>
                              GestureDetector(
                                child: BlocBuilder<DashboardBloc,
                                    DashboardState>(
                                  buildWhen: (previous, current) =>
                                  current is ChangeDashBoardNav,
                                  builder: (context, state) {
                                    int currentPositionOfBottomNav =
                                        BlocProvider
                                            .of<DashboardBloc>(context)
                                            .bottomNavPos;
                                    return Container(
                                        color: Provider
                                            .of<ThemeNotifier>(context)
                                            .currentTheme
                                            .bottomNavColor,
                                        width: width / bottomNavTabs.length,
                                        child: Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            SvgPicture.asset(
                                              "assets/icons/${bottomNavTabs[index]}.svg",
                                              color: currentPositionOfBottomNav ==
                                                  index
                                                  ? selectedColor[index]
                                                  : Provider
                                                  .of<ThemeNotifier>(
                                                  context)
                                                  .currentTheme
                                                  .inactiveBottomNavbarIconColor,
                                              width: 41.24.minSp,
                                              height: 60.minSp,
                                            ),
                                            // SizedBox(height: 0.minSp),
                                            // Text(
                                            //   bottomNavTabs[index],
                                            //   style: GoogleFonts.roboto(
                                            //     color: currentPositionOfBottomNav ==
                                            //             index
                                            //         ? selectedColor[index]
                                            //         : Provider.of<ThemeNotifier>(
                                            //                 context)
                                            //             .currentTheme
                                            //             .inactiveBottomNavbarIconColor,
                                            //     fontSize: 13.minSp,
                                            //     fontWeight: FontWeight.w400,
                                            //   ),
                                            // ),
                                          ],
                                        ));
                                  },
                                ),
                                onTap: () {
                                  BlocProvider.of<DashboardBloc>(context)
                                      .switchBottomNavPos(index);
                                },
                              ),
                        )),
                  ),
                  drawerEnableOpenDragGesture: false,
                  key: _scaffoldKey,
                  backgroundColor:
                  Provider
                      .of<ThemeNotifier>(context)
                      .currentTheme
                      .bgColor,
                  drawerEdgeDragWidth: 0.0,
                  // endDrawer: DrawerWithAlert(
                  //   drawerIndex: drawerIndex,
                  //   drawerName: drawerName,
                  // ),
                  appBar: CustomAppBar(choiceAction: choiceAction),
                  body: Row(
                    children: [
                      LayoutBuilder(builder:
                          (BuildContext context, BoxConstraints constraints) {
                        return SizedBox(
                          height: constraints.maxHeight,
                          width: width,
                          child: Column(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 0.h, horizontal: 0.w),
                                height: constraints.maxHeight,
                                // child: a[currentPositionOfLeftCarousel]
                                //     [currentPositionOfCarousel],
                                child:
                                BlocBuilder<DashboardBloc, DashboardState>(
                                    buildWhen: (previous, current) =>
                                    current is ChangeDashBoardNav,
                                    builder: (context, state) {
                                      int bottomNavPos =
                                          BlocProvider
                                              .of<DashboardBloc>(
                                              context)
                                              .bottomNavPos;
                                      return IndexedStack(
                                        index: bottomNavPos,
                                        children: list,
                                      );
                                    }),
                              ),
                            ],
                          ),
                        );
                      })
                    ],
                  ),
                ),
              );
            } else if (state is DashboardPageError) {
              //pop
              // WidgetsBinding.instance.addPostFrameCallback((_) {
              //   Navigator.pop(context);
              //   CustomAlert.showCustomScaffoldMessenger(
              //       context, state.message, AlertType.error);
              // });
              return Scaffold(
                // appBar: CustomAppBar(choiceAction: choiceAction),
                // endDrawer: DrawerWithAlert(
                //   drawerIndex: drawerIndex,
                //   drawerName: drawerName,
                // ),
                body: Center(
                  child: SizedBox(
                    height: 600.h,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text("ERROR IN FETCHING DATA. REFRESH LATER",
                            style: GoogleFonts.roboto(
                              color: CommonColors.blue,
                              fontSize: ThemeNotifier.medium.minSp,
                              fontWeight: FontWeight.w500,
                            )),
                        const SizedBox(height: 20),
                        CustomButton(
                          text: "REFRESH",
                          onPressed: () {
                            LoaderUtility.showLoader(
                                context,
                                BlocProvider.of<DashboardBloc>(context)
                                    .loadInitialData())
                                .then((s) {})
                                .catchError((e) {
                              CustomAlert.showCustomScaffoldMessenger(context,
                                  "Error in loading data", AlertType.error);
                            });
                          },
                        )
                      ],
                    ),
                  ),
                ),
              );
            }
            return const CustomLoader();
          }),
        ),
      ),
    );
  }
}
