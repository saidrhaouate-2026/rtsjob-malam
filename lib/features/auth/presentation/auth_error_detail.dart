import 'package:material_ui/material_ui.dart';

/// Code technique de l'erreur, en petit, pour pouvoir diagnostiquer.
class AuthErrorDetail extends StatelessWidget {
  const AuthErrorDetail(this.detail, {super.key});

  final String? detail;

  @override
  Widget build(BuildContext context) {
    if (detail == null || detail!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, top: 6, end: 16),
      child: SelectableText(
        detail!,
        textDirection: TextDirection.ltr,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
