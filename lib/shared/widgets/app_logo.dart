import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Logo Mâlem : bulle de discussion avec un « M » (le client propose,
/// l'artisan répond), sur un carré orange arrondi.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Mâlem',
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dessin sur une grille de 100 × 100, mis à l'échelle.
    canvas.scale(size.width / 100, size.height / 100);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 100),
        const Radius.circular(24),
      ),
      Paint()..color = AppColors.artisanAccent,
    );
    final bubble = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(16, 26, 84, 68),
          const Radius.circular(8),
        ),
      )
      ..moveTo(32, 66)
      ..lineTo(46, 66)
      ..lineTo(32, 80)
      ..close();
    canvas.drawPath(bubble, Paint()..color = AppColors.clientText);
    final m = Path()
      ..moveTo(38, 57)
      ..lineTo(38, 37)
      ..lineTo(50, 50)
      ..lineTo(62, 37)
      ..lineTo(62, 57);
    canvas.drawPath(
      m,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
