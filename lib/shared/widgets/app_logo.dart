import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Logo Hand : repère de carte orange avec un « H » souriant (un artisan
/// près de chez vous), sur un carré bleu arrondi.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Hand',
      image: true,
      child: CustomPaint(size: Size.square(size), painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Dessin sur une grille de 512 × 512 (même tracé que l'icône), mis à
    // l'échelle.
    canvas.scale(size.width / 512, size.height / 512);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 512, 512),
        const Radius.circular(112),
      ),
      Paint()..color = AppColors.clientAccent,
    );
    final pin = Path()
      ..moveTo(256, 64)
      ..cubicTo(174, 64, 114, 124, 114, 204)
      ..cubicTo(114, 304, 256, 440, 256, 440)
      ..cubicTo(256, 440, 398, 304, 398, 204)
      ..cubicTo(398, 124, 338, 64, 256, 64)
      ..close();
    canvas.drawPath(pin, Paint()..color = AppColors.artisanAccent);
    canvas.drawCircle(
      const Offset(256, 204),
      92,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final blue = Paint()..color = AppColors.clientAccent;
    for (final r in const [
      Rect.fromLTWH(210, 146, 30, 96),
      Rect.fromLTWH(272, 146, 30, 96),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(10)),
        blue,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(210, 180, 92, 26),
        const Radius.circular(8),
      ),
      blue,
    );
    final smile = Path()
      ..moveTo(213, 254)
      ..quadraticBezierTo(256, 282, 299, 254);
    canvas.drawPath(
      smile,
      Paint()
        ..color = AppColors.clientAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}
