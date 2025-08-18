import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:water_metering/utils/pok.dart';
import '../../../theme/theme2.dart';

class PolygonButton extends StatelessWidget {
  final String text;
  final Widget child;

  const PolygonButton({super.key, required this.text, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeNotifier>(context).currentTheme;

    // Calculate text width
    final TextPainter textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.robotoMono(
          fontSize: ThemeNotifier.small.minSp,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();

    final double textWidth = textPainter.width;
    final double padding = 60.w; // Increased horizontal padding
    final double buttonWidth = textWidth + padding;
    final double buttonHeight = 40.h;

    return CustomPaint(
      painter: _PolygonBorderPainter(
        borderColor: theme.profileBorderColor,
        bgColor: theme.primaryContainer,
      ),
      child: Container(
        alignment: Alignment.centerLeft,
        width: buttonWidth,
        height: buttonHeight,
        padding: EdgeInsets.symmetric(horizontal: 30.w), // Increased padding
        child: Text(
          text,
          style: GoogleFonts.robotoMono(
            fontSize: ThemeNotifier.small.minSp,
            color: theme.basicAdvanceTextColor,
          ),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _PolygonBorderPainter extends CustomPainter {
  final Color borderColor;
  final Color bgColor;

  _PolygonBorderPainter({required this.borderColor, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = Colors.transparent // No fill on left edge
      ..style = PaintingStyle.fill;

    final bgPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - 30.w, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height / 2)
      ..close();

    canvas.drawPath(bgPath, bgPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(bgPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
