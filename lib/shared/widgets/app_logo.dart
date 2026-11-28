import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Logo carré Mâlem (en attendant l'icône définitive).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: Icon(Icons.handyman, color: colors.onPrimary, size: size / 2),
    );
  }
}
