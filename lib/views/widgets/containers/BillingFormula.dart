import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';
import 'package:water_metering/view_model/data_post_requests.dart';

import '../../../bloc/dashboardBloc/dashboardBloc.dart';
import '../../../main.dart';
import '../../../theme/theme2.dart';
import '../../../utils/alert_message.dart';
import '../../../utils/new_loader.dart';
import '../../../view_model/loginPostRequests.dart';
import '../../table/fields/ChamferedTextWidget.dart';
import 'customButton.dart';

class BillingFormula extends StatefulWidget {
  const BillingFormula({super.key});

  @override
  State<BillingFormula> createState() => _BillingFormulaState();
}

class _BillingFormulaState extends State<BillingFormula> {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        splashColor: Provider.of<ThemeNotifier>(context, listen: false)
            .currentTheme
            .splashColor,
        splashFactory: InkRipple.splashFactory,
        onTap: () async {
          String? billingFormula = BlocProvider.of<DashboardBloc>(context)
              .filterData
              ?.summaryFormattedtext;

          if (billingFormula == null) {
            CustomAlert.showCustomScaffoldMessenger(
              context,
              "Please select a project in the TRENDS page first.",
              AlertType.error,
            );
            return;
          }

          // Show the dialog and get the new formula
          String? newFormula = await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext dialogContext) {
              return BillingFormulaDialog(billingFormula: billingFormula);
            },
          );

          // If the new formula is null, return early
          if (newFormula == null) return;

          // Show loader and set the new billing formula
          LoaderUtility.showLoader(
            context,
            BlocProvider.of<DashboardBloc>(context)
                .setBillingFormula(newFormula),
          ).then((s) {
            // Show success message
            CustomAlert.showCustomScaffoldMessenger(
              context,
              "Billing formula set successfully",
              AlertType.success,
            );
          }).catchError((error) {
            CustomAlert.showCustomScaffoldMessenger(
              mainNavigatorKey.currentContext!,
              error.toString(),
              AlertType.error,
            );
          });
        },
        child: Container(
          decoration: BoxDecoration(
              color: Provider.of<ThemeNotifier>(context)
                  .currentTheme
                  .dropDownColor,
              border: Border(
                left: BorderSide(
                  color: CommonColors.green,
                  width: 12.minSp,
                ),
              )),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Set Billing Formula",
                    style: GoogleFonts.roboto(
                      fontSize: ThemeNotifier.large.minSp,
                      fontWeight: FontWeight.w500,
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .basicAdvanceTextColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.edit,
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
    );
  }
}

class BillingFormulaDialog extends StatefulWidget {
  const BillingFormulaDialog({
    super.key,
    required this.billingFormula,
  });

  final String billingFormula;

  @override
  State<BillingFormulaDialog> createState() => _BillingFormulaDialogState();
}

class _BillingFormulaDialogState extends State<BillingFormulaDialog> {
  late List<String> tiers;
  late List<TextEditingController> amountControllers;

  @override
  void initState() {
    super.initState();
    _parseBillingFormula();
  }

  void _parseBillingFormula() {
    // Parse the billing formula string to extract tiers and amounts
    List<String> parts = widget.billingFormula.split('<');
    tiers = ['Fixed'];
    amountControllers = [];

    for (int i = 0; i < parts.length; i++) {
      if (i == 0) {
        amountControllers.add(TextEditingController(text: parts[i]));
      } else {
        List<String> subParts = parts[i].split(':');
        if (subParts.length == 2) {
          tiers.add('0-${subParts[0]}');
          amountControllers.add(TextEditingController(text: subParts[1]));
        } else if (subParts.length == 1) {
          tiers.add('${tiers.last.split('-').last}+');
          amountControllers.add(TextEditingController(text: subParts[0]));
        }
      }
    }
  }

  String _buildBillingFormula() {
    String formula = amountControllers[0].text;
    for (int i = 1; i < tiers.length; i++) {
      String threshold = tiers[i].replaceAll('+', '').split('-').last;
      formula += '<$threshold:${amountControllers[i].text}';
    }
    return formula;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(0.0),
      ),
      backgroundColor:
          Provider.of<ThemeNotifier>(context).currentTheme.dialogBG,
      child: SingleChildScrollView(
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Provider.of<ThemeNotifier>(context)
                  .currentTheme
                  .gridLineColor,
              width: 3.minSp,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChamferedTextWidget2(
                    text: "SET BILLING FORMULA",
                    borderColor: Provider.of<ThemeNotifier>(context)
                        .currentTheme
                        .gridLineColor,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Provider.of<ThemeNotifier>(context)
                          .currentTheme
                          .gridLineColor,
                    ),
                    onPressed: () {
                      if (mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: 20.h - 8),
              Container(
                color: Provider.of<ThemeNotifier>(context)
                    .currentTheme
                    .gridLineColor,
                height: 1.h,
              ),
              _buildTable(context),
              Container(
                color: Provider.of<ThemeNotifier>(context)
                    .currentTheme
                    .gridLineColor,
                height: 1.h,
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CustomButton(
                    text: "CANCEL",
                    isRed: true,
                    onPressed: () {
                      if (mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  CustomButton(
                    text: "SUBMIT",
                    onPressed: () {
                      if (mounted)
                        Navigator.of(context).pop(_buildBillingFormula());
                    },
                  ),
                ],
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    return Table(
      columnWidths: {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(2),
      },
      border: TableBorder.symmetric(
        inside: BorderSide(
          color: Provider.of<ThemeNotifier>(context).currentTheme.gridLineColor,
          width: 1,
        ),
      ),
      children: [
        TableRow(
          children: [
            _buildTableHeaderCell("Tier"),
            _buildTableHeaderCell("Amount"),
          ],
        ),
        for (int i = 0; i < tiers.length; i++)
          TableRow(
            children: [
              _buildTableCell(tiers[i]),
              _buildTableCellTextField(amountControllers[i]),
            ],
          ),
      ],
    );
  }

  Widget _buildTableHeaderCell(String text) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color:
                Provider.of<ThemeNotifier>(context).currentTheme.gridLineColor,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.roboto(
            fontSize: ThemeNotifier.medium.minSp,
            fontWeight: FontWeight.bold,
            color: Provider.of<ThemeNotifier>(context)
                .currentTheme
                .basicAdvanceTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildTableCell(String text) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color:
                Provider.of<ThemeNotifier>(context).currentTheme.gridLineColor,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.roboto(
            fontSize: ThemeNotifier.medium.minSp,
            color: Provider.of<ThemeNotifier>(context)
                .currentTheme
                .basicAdvanceTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildTableCellTextField(TextEditingController controller) {
    return Center(
      child: TextField(
        controller: controller,
        style: GoogleFonts.roboto(
          fontSize: ThemeNotifier.medium.minSp,
          color: Provider.of<ThemeNotifier>(context)
              .currentTheme
              .basicAdvanceTextColor,
        ),
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
        ),
      ),
    );
  }
}
