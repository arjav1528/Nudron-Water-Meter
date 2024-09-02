import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../../../bloc/dashboardBloc/dashboardState.dart';
import '../../../../theme/theme2.dart';
import '../../../../utils/biometric_helper.dart';
import '../../../../utils/pok.dart';
import '../../../../utils/toggle_button.dart';
import '../../../../views/table/fields/ChamferedTextWidget.dart';
import '../../../../views/widgets/containers/customButton.dart';
import '../../../../views/widgets/containers/customTextField.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../changeNotifiers/NudronChangeNotifiers.dart';
import '../../../../utils/alert_message.dart';
import '../../../../utils/misc_functions.dart';
import '../../../../utils/new_loader.dart';
import '../../../../view_model/custom_exception.dart';
import '../../../../view_model/loginPostRequests.dart';
import '../../containers/PasswordController.dart';
import '2fadisabled.dart';
import 'country_code_picker2.dart';

class ProfileDrawer extends StatefulWidget {
  const ProfileDrawer({super.key});

  @override
  _ProfileDrawerState createState() {
    return _ProfileDrawerState();
  }
}

class _ProfileDrawerState extends State<ProfileDrawer> {
  String dropdownValue = 'D';
  bool is2FAEnabled = NudronRandomStuff.isAuthEnabled.value ||
      NudronRandomStuff.isBiometricEnabled.value;
  CountryCode? selectedCountryCode = CountryCode(code: "IN");
  var newPasswordController = ObscuringTextEditingController();
  var oldPasswordController = ObscuringTextEditingController();
  var confirmNewPasswordController = ObscuringTextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _activationCodeController =
      TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  TextEditingController emailOtpFieldController = TextEditingController();
  TextEditingController phoneOtpFieldController = TextEditingController();
  bool showAuthenticationDialog = false;
  bool showDisableConfirm = false;

  // late String oldPhone;
  // late String oldEmail;
  // late String oldName;

  @override
  void initState() {
    super.initState();
    NudronRandomStuff.isAuthEnabled.addListener(() {
      print(
          "isAuthEnabled changed to ${NudronRandomStuff.isAuthEnabled.value}");
      if (mounted) {
        setState(() {
          is2FAEnabled = NudronRandomStuff.isAuthEnabled.value ||
              NudronRandomStuff.isBiometricEnabled.value;
        });
      }
    });
    NudronRandomStuff.isBiometricEnabled.addListener(() {
      if (mounted) {
        print(
            "isBiometricEnabled changed to ${NudronRandomStuff.isBiometricEnabled.value}");
        setState(() {
          is2FAEnabled = NudronRandomStuff.isBiometricEnabled.value ||
              NudronRandomStuff.isAuthEnabled.value;
        });
      }
    });

    _nameController.text =
        BlocProvider.of<DashboardBloc>(context, listen: false).userInfo.name;
    _emailController.text =
        BlocProvider.of<DashboardBloc>(context, listen: false).userInfo.email;
    _phoneController.text =
        BlocProvider.of<DashboardBloc>(context, listen: false).userInfo.phone;
  }

  // bool emailChanged() {
  //   return _emailController.text !=
  //       BlocProvider.of<HomeBloc>(context, listen: false).userInfo.email;
  // }
  //
  // getPhoneNumberFull() {
  //   return (selectedCountryCode?.dialCode ?? '') + (_phoneController.text);
  // }
  //
  // bool phoneChanged() {
  //   print("Phone number is ${getPhoneNumberFull()}");
  //   return getPhoneNumberFull() !=
  //       BlocProvider.of<HomeBloc>(context, listen: false).userInfo.phone;
  // }
  Future<bool> disableBiometric() async {
    BiometricHelper biometricHelper = BiometricHelper();
    bool isSetup = await biometricHelper.isBiometricSetup();
    if (isSetup) {
      await biometricHelper.isCorrectBiometric().then((value) async {
        if (value) {
          showDisableConfirm = false;
          await biometricHelper.toggleBiometric(false);
          CustomAlert.showCustomScaffoldMessenger(
              context, "Biometric Authentication Disabled", AlertType.success);
          return true;
        } else {
          CustomAlert.showCustomScaffoldMessenger(
              context, "Biometric Authentication Failed", AlertType.error);
          return false;
        }
      }).catchError((e) {
        CustomAlert.showCustomScaffoldMessenger(
            context, e.toString(), AlertType.error);
        return false;
      });
    } else {
      CustomAlert.showCustomScaffoldMessenger(
          context,
          "Biometric Authentication is not set up on this device",
          AlertType.error);
      return false;
    }
    return false;
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool emailChanged() {
    return _emailController.text !=
        BlocProvider.of<DashboardBloc>(context, listen: false).userInfo.email;
  }

  getPhoneNumberFull() {
    return (selectedCountryCode?.dialCode ?? '') + (_phoneController.text);
  }

  bool phoneChanged() {
    return getPhoneNumberFull() !=
        BlocProvider.of<DashboardBloc>(context, listen: false).userInfo.phone;
  }

  void checkAllTextFields() {
    if (_emailController.text.isNotEmpty) {
      if (MiscellaneousFunctions.isEmailValid(_emailController.text) == false) {
        throw CustomException("Invalid Email");
      }
    }
    if (_phoneController.text.isNotEmpty) {
      if (selectedCountryCode == null ||
          selectedCountryCode!.dialCode == null) {
        throw CustomException("Invalid Country Code");
      }
    }
    if (oldPasswordController.text.isEmpty) {
      throw CustomException("Password (old) cannot be empty");
    }
    if (oldPasswordController.text.length < 8) {
      throw CustomException(
          "Password (old) must be at least 8 characters long");
    }
    if (newPasswordController.text.isNotEmpty &&
        newPasswordController.text.length < 8) {
      throw CustomException(
          "Password (new) must be at least 8 characters long");
    }
    if (newPasswordController.text.isNotEmpty &&
        newPasswordController.text != confirmNewPasswordController.text) {
      throw CustomException(
          "Password (new) and Confirm Password (new) do not match");
    }
  }

  void updateProfile(context) async {
    try {
      BlocProvider.of<DashboardBloc>(context, listen: false).updateProfile();
    } catch (e) {
      CustomAlert.showCustomScaffoldMessenger(
          context, e.toString(), AlertType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    // UserInfo? userInfo =
    //     BlocProvider.of<DashboardBloc>(context, listen: false).userInfo;
    //
    // bool isDark = Provider.of<ThemeNotifier>(context, listen: true).isDark;
    // double width = MediaQuery.of(context).size.width;
    // double height = MediaQuery.of(context).size.height;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: BlocBuilder<DashboardBloc, DashboardState>(
            buildWhen: (previous, current) {
          if (current is UserInfoUpdate) {
            print("Profile Updated Successfully!");
            CustomAlert.showCustomScaffoldMessenger(
                context, "Profile Updated Successfully!", AlertType.success);
            return true;
          }
          return false;
        }, builder: (context, state) {
          return LayoutBuilder(builder: (context, constraints) {
            return Column(
              children: [
                Container(
                  height: 3.h,
                  color: CommonColors.blue,
                ),
                Container(
                  height: constraints.maxHeight - 6.h,
                  child: SingleChildScrollView(
                    child: Container(
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .bgColor,
                      child: Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 0),
                          child: Column(children: [
                            const SizedBox(height: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ChamferedTextWidget(
                                  text: "USER",
                                  fillColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .bgColor,
                                  bgColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .profileChamferColor,
                                  textColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .drawerHeadingColor,
                                  // text: "EEFWEFEW",
                                  borderColor:
                                      Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 11.w, vertical: 13.h),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                    color: Provider.of<ThemeNotifier>(context)
                                        .currentTheme
                                        .profileBorderColor,
                                    width: 3.minSp,
                                  )),
                                  child: Column(
                                    children: [
                                      CustomTextField(
                                        controller: _nameController,
                                        iconPath: 'assets/icons/profile.svg',
                                        hintText: 'Enter Full Name',
                                        keyboardType: TextInputType.name,
                                      ),
                                      SizedBox(height: 8.h),
                                      CustomTextField(
                                        controller: _emailController,
                                        iconPath: 'assets/icons/mail.svg',
                                        hintText: 'Enter Email',
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),
                                      SizedBox(height: 8.h),
                                      CustomTextField(
                                        controller: _phoneController,
                                        hintText: 'Enter Phone number',
                                        keyboardType: TextInputType.phone,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        prefixIcon: Container(
                                          // width: 60.w,
                                          padding:
                                              EdgeInsets.only(left: 16.w - 8),
                                          decoration: const BoxDecoration(
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(10),
                                                bottomLeft: Radius.circular(10),
                                              ),
                                              color: Colors.transparent),
                                          // width: 42.w,
                                          // height: 51.h,
                                          child: CountryCodePicker2(
                                            dropDownColor:
                                                Provider.of<ThemeNotifier>(
                                                        context)
                                                    .currentTheme
                                                    .textFieldBGProfile,
                                            height: 30.78.h,
                                            decoration: const BoxDecoration(
                                              color: Colors.transparent,
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(10),
                                                bottomLeft: Radius.circular(10),
                                              ),
                                            ),
                                            onChanged:
                                                (CountryCode countryCode) {
                                              selectedCountryCode = countryCode;
                                            },
                                            getPhoneNumberWithoutCountryCode:
                                                (String phoneNumber) async {
                                              await Future.delayed(
                                                  const Duration(
                                                      milliseconds: 100));
                                              _phoneController.text =
                                                  phoneNumber;
                                            },
                                            // isEditable: false,
                                            initialSelection:
                                                _phoneController.text,
                                            allowedCountryCodes: const [
                                              'IN',
                                              'US'
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Container(
                                        height: 1.h,
                                        color:
                                            Provider.of<ThemeNotifier>(context)
                                                .currentTheme
                                                .profileBorderColor,
                                      ),
                                      SizedBox(height: 8.h),
                                      PasswordTextField(
                                        controller: oldPasswordController,
                                        hint: "Enter current password",
                                      ),
                                      SizedBox(height: 8.h),
                                      PasswordTextField(
                                        controller: newPasswordController,
                                        hint: "Enter new password",
                                      ),
                                      SizedBox(height: 8.h),
                                      PasswordTextField(
                                        controller:
                                            confirmNewPasswordController,
                                        hint: "Confirm new password",
                                      ),
                                      SizedBox(height: 16.h),
                                      CustomButton(
                                        text: "SUBMIT",
                                        onPressed: () async {
                                          try {
                                            if (kDebugMode) {
                                              print("Checking all text fields");
                                            }

                                            checkAllTextFields();
                                          } catch (e) {
                                            if (kDebugMode) {
                                              print(
                                                  "Error in checking all text fields $e");
                                            }
                                            CustomAlert
                                                .showCustomScaffoldMessenger(
                                                    context,
                                                    e.toString(),
                                                    AlertType.error);
                                            return;
                                          }
                                          LoaderUtility.showLoader(
                                                  context,
                                                  LoginPostRequests.updateInfo(
                                                      oldPasswordController
                                                          .text,
                                                      _nameController.text,
                                                      emailChanged()
                                                          ? _emailController
                                                              .text
                                                          : '',
                                                      phoneChanged()
                                                          ? getPhoneNumberFull()
                                                          : '',
                                                      newPasswordController
                                                          .text))
                                              .then((s) async {
                                            oldPasswordController.clear();
                                            newPasswordController.clear();
                                            confirmNewPasswordController
                                                .clear();

                                            updateProfile(context);
                                          }).catchError((e) {
                                            CustomAlert
                                                .showCustomScaffoldMessenger(
                                                    context,
                                                    e.toString(),
                                                    AlertType.error);
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ChamferedTextWidget(
                                  text: "AUTHENTICATION",
                                  fillColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .bgColor,
                                  bgColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .profileChamferColor,
                                  textColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .drawerHeadingColor,
                                  // text: "EEFWEFEW",
                                  borderColor:
                                      Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                ),
                                Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 11.w, vertical: 13.h),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                      width: 3.minSp,
                                    )),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Padding(
                                              padding:
                                                  EdgeInsets.only(left: 8.w),
                                              child: Text(
                                                "Two Factor Authentication",
                                                style: GoogleFonts.roboto(
                                                  fontSize: ThemeNotifier
                                                      .medium.minSp,
                                                  color: Provider.of<
                                                              ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .basicAdvanceTextColor,
                                                ),
                                              ),
                                            ),
                                            ToggleButtonCustom(
                                              index: is2FAEnabled ? 1 : 0,
                                              dontChangeImmediately: true,
                                              tabs: const ["NO", "YES"],
                                              onTap: (int newIndex) {
                                                if (newIndex == 1) {
                                                  if (!is2FAEnabled) {
                                                    setState(() {
                                                      showAuthenticationDialog =
                                                          true;
                                                      showDisableConfirm =
                                                          false;
                                                    });
                                                  }
                                                } else {
                                                  if (is2FAEnabled) {
                                                    setState(() {
                                                      showDisableConfirm = true;
                                                      showAuthenticationDialog =
                                                          false;
                                                    });
                                                  }
                                                }
                                              },
                                              backgroundColor:
                                                  Provider.of<ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .toggleColor,
                                              selectedTextColor: Colors.white,
                                              unselectedTextColor:
                                                  Provider.of<ThemeNotifier>(
                                                          context)
                                                      .currentTheme
                                                      .tableText,
                                              width: 112,
                                              height: 30,
                                              smallerHeight: 25,
                                              smallerWidth: 53,
                                              fontSize:
                                                  ThemeNotifier.extrasmall,
                                              leftGap: 3,
                                              verticalGap: 2.5,
                                              tabColor: CommonColors.red,
                                              tabColor2:
                                                  const Color(0xFF00BC8A),
                                            ),
                                          ],
                                        ),
                                        Visibility(
                                            visible: showDisableConfirm,
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 15.h),
                                              child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    CustomButton(
                                                      text: "CANCEL",
                                                      onPressed: () {
                                                        setState(() {
                                                          showDisableConfirm =
                                                              false;
                                                        });
                                                      },
                                                      isRed: true,
                                                    ),
                                                    SizedBox(width: 40.w),
                                                    CustomButton(
                                                      text: "CONFIRM",
                                                      onPressed: () {
                                                        if (NudronRandomStuff
                                                            .isAuthEnabled
                                                            .value) {
                                                          LoaderUtility.showLoader(
                                                                  context,
                                                                  LoginPostRequests
                                                                      .disableTwoFactorAuth())
                                                              .then((s) {
                                                            NudronRandomStuff
                                                                .isAuthEnabled
                                                                .value = false;
                                                            setState(() {
                                                              showDisableConfirm =
                                                                  false;
                                                              is2FAEnabled =
                                                                  false;
                                                            });
                                                            CustomAlert
                                                                .showCustomScaffoldMessenger(
                                                                    context,
                                                                    "Two Factor Authentication Disabled",
                                                                    AlertType
                                                                        .success);
                                                          }).catchError((e) {
                                                            CustomAlert
                                                                .showCustomScaffoldMessenger(
                                                                    context,
                                                                    e
                                                                        .toString(),
                                                                    AlertType
                                                                        .error);
                                                          });
                                                        } else if (NudronRandomStuff
                                                            .isBiometricEnabled
                                                            .value) {
                                                          disableBiometric()
                                                              .then((value) {})
                                                              .catchError((e) {
                                                            CustomAlert
                                                                .showCustomScaffoldMessenger(
                                                                    context,
                                                                    e
                                                                        .toString(),
                                                                    AlertType
                                                                        .error);
                                                          });
                                                          showDisableConfirm =
                                                              false;
                                                        }
                                                      },
                                                    ),
                                                  ]),
                                            )),
                                        showAuthenticationDialog
                                            ? TwoFADisabled(
                                                closeFunction: () {
                                                  setState(() {
                                                    showAuthenticationDialog =
                                                        false;
                                                  });
                                                },
                                              )
                                            : Container(),
                                      ],
                                    )),
                              ],
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ChamferedTextWidget(
                                  text: "ADD PROJECT",
                                  fillColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .bgColor,
                                  bgColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .profileChamferColor,
                                  textColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .drawerHeadingColor,
                                  // text: "EEFWEFEW",
                                  borderColor:
                                      Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                ),
                                Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 11.w, vertical: 13.h),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                      width: 3.minSp,
                                    )),
                                    child: Column(
                                      children: [
                                        CustomTextField(
                                          controller: _activationCodeController,
                                          hintText: 'Enter activation code',
                                          keyboardType: TextInputType.text,
                                          prefixIcon: Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 16.w),
                                              child: Icon(
                                                Icons.key,
                                                color:
                                                    Provider.of<ThemeNotifier>(
                                                            context)
                                                        .currentTheme
                                                        .textfieldHintColor,
                                              )),
                                          // suffixIcon: GestureDetector(
                                          //   //clipboard paste
                                          //     onTap: () {
                                          //       FlutterClipboard.paste().then((value) {
                                          //         String code = value.toString().split("=").last;
                                          //         _activationCodeController.text = code;
                                          //       });
                                          //     },
                                          //     child: Icon(
                                          //       Icons.content_paste_go_outlined,
                                          //       color: Provider.of<ThemeNotifier>(context)
                                          //           .currentTheme
                                          //           .textfieldHintColor,
                                          //     )),
                                        ),
                                        SizedBox(height: 16.h),
                                        CustomButton(
                                          text: "SUBMIT",
                                          onPressed: () async {
                                            if (_activationCodeController
                                                .text.isEmpty) {
                                              CustomAlert
                                                  .showCustomScaffoldMessenger(
                                                      context,
                                                      "Activation code cannot be empty",
                                                      AlertType.error);
                                              return;
                                            }

                                            LoaderUtility.showLoader(
                                                    context,
                                                    LoginPostRequests.addProject(
                                                        _activationCodeController
                                                            .text))
                                                .then((s) async {
                                              BlocProvider.of<DashboardBloc>(
                                                      context,
                                                      listen: false)
                                                  .checkAndAddProject(s);
                                              _activationCodeController.clear();
                                            }).catchError((e) {
                                              CustomAlert
                                                  .showCustomScaffoldMessenger(
                                                      context,
                                                      e.toString(),
                                                      AlertType.error);
                                            });
                                          },
                                        ),
                                      ],
                                    )),
                              ],
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ChamferedTextWidget(
                                  text: "LOGOUT",
                                  fillColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .bgColor,
                                  bgColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .profileChamferColor,
                                  textColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .drawerHeadingColor,
                                  // text: "EEFWEFEW",
                                  borderColor:
                                      Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                ),
                                Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 11.w, vertical: 13.h),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                      width: 3.minSp,
                                    )),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(left: 8.w),
                                          child: Text(
                                            "Log out from this app",
                                            style: GoogleFonts.roboto(
                                              fontSize:
                                                  ThemeNotifier.medium.minSp,
                                              color: Provider.of<ThemeNotifier>(
                                                      context)
                                                  .currentTheme
                                                  .basicAdvanceTextColor,
                                            ),
                                          ),
                                        ),
                                        CustomButton(
                                          text: "LOGOUT",
                                          dynamicWidth: true,
                                          // width: 154.w,
                                          onPressed: () async {
                                            LoaderUtility.showLoader(context,
                                                    NudronRandomStuff.logout())
                                                .then((s) {
                                              CustomAlert
                                                  .showCustomScaffoldMessenger(
                                                      context,
                                                      "Logged out successfully!",
                                                      AlertType.success);
                                            }).catchError((e) {
                                              CustomAlert
                                                  .showCustomScaffoldMessenger(
                                                      context,
                                                      e.toString(),
                                                      AlertType.error);
                                            });
                                          },
                                          isRed: true,
                                        ),
                                      ],
                                    )),

                                // const MenuBarContainer(
                                //     "Global Logout", double.infinity, 36.19),
                              ],
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ChamferedTextWidget(
                                  text: "GLOBAL LOGOUT",
                                  fillColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .bgColor,
                                  bgColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .profileChamferColor,
                                  textColor: Provider.of<ThemeNotifier>(context)
                                      .currentTheme
                                      .drawerHeadingColor,
                                  // text: "EEFWEFEW",
                                  borderColor:
                                      Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                ),
                                Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 11.w, vertical: 13.h),
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                      color: Provider.of<ThemeNotifier>(context)
                                          .currentTheme
                                          .profileBorderColor,
                                      width: 3.minSp,
                                    )),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(left: 8.w),
                                          child: Text(
                                            "Log out of all devices",
                                            style: GoogleFonts.roboto(
                                              fontSize:
                                                  ThemeNotifier.medium.minSp,
                                              color: Provider.of<ThemeNotifier>(
                                                      context)
                                                  .currentTheme
                                                  .basicAdvanceTextColor,
                                            ),
                                          ),
                                        ),
                                        CustomButton(
                                          text: "GLOBAL LOGOUT",
                                          dynamicWidth: true,
                                          // width: 154.w,
                                          onPressed: () async {
                                            LoaderUtility.showLoader(
                                                    context,
                                                    LoginPostRequests
                                                        .globalLogout())
                                                .then((s) {
                                              CustomAlert
                                                  .showCustomScaffoldMessenger(
                                                      context,
                                                      "Logged out of all devices",
                                                      AlertType.success);
                                            }).catchError((e) {
                                              CustomAlert
                                                  .showCustomScaffoldMessenger(
                                                      context,
                                                      e.toString(),
                                                      AlertType.error);
                                            });
                                          },
                                          isRed: true,
                                        ),
                                      ],
                                    )),

                                // const MenuBarContainer(
                                //     "Global Logout", double.infinity, 36.19),
                              ],
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                          ])),
                    ),
                  ),
                ),
                Container(
                  height: 3.h,
                  color: CommonColors.blue,
                ),
              ],
            );
          });
        }),
      ),
    );
  }
}

// class CustomRowColumn extends StatelessWidget {
//   CustomRowColumn({required this.children, Key? key, this.width = 400})
//       : super(key: key);
//   List<Widget> children;
//   double width;
//
//   @override
//   Widget build(BuildContext context) {
//     print("CustomRowColumn build");
//     print(MediaQuery.of(context).size.width);
//     if (MediaQuery.of(context).size.width > width) {
//       return Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: children,
//       );
//     } else {
//       //add padding between the children
//       List<Widget> newchildren = [];
//       for (int i = 0; i < children.length; i++) {
//         newchildren.add(children[i]);
//         if (i != children.length - 1) {
//           newchildren.add(const SizedBox(
//             height: 10,
//           ));
//         }
//       }
//       print(newchildren);
//       return Column(
//         children: newchildren,
//       );
//     }
//   }
// }
