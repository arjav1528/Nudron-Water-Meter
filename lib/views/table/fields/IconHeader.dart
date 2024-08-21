import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';

import '../../../theme/theme2.dart';

class CustomIconButton extends StatelessWidget {
  final String tooltipMessage;
  final String iconAsset;
  final VoidCallback onTap;

  const CustomIconButton({
    super.key,
    required this.tooltipMessage,
    required this.iconAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _showCustomTooltip(context);
        onTap();
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Call the same onTap as GestureDetector
            _showCustomTooltip(context);
            onTap();
          },
          splashColor: Provider.of<ThemeNotifier>(context, listen: false)
              .currentTheme
              .splashColor,
          highlightColor: Provider.of<ThemeNotifier>(context, listen: false)
              .currentTheme
              .splashColor,
          child: Container(
            // width: 30.minSp,
            height: 25.h,
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(2.minSp),
            ),
            child: SvgPicture.asset(
              iconAsset,
              width: 19.minSp,
              // fit: BoxFit.contain,
              // height: 16.minSp,
              color: Provider.of<ThemeNotifier>(context, listen: false)
                  .currentTheme
                  .tableText,
              semanticsLabel: 'Icon',
            ),
          ),
        ),
      ),
    );
  }

  void _showCustomTooltip(BuildContext context) {
    // Find the position of the icon on the screen
    final renderBox = context.findRenderObject() as RenderBox;
    final position = renderBox.localToGlobal(Offset.zero);

    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: position.dy + 40.h, // Adjust these values as needed
        left: position.dx, // Adjust these values as needed
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4.0),
            ),
            child: Text(
              tooltipMessage,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 1), () {
      overlayEntry.remove();
    });
  }
}
