import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

/// Bouton « langue » pour la barre du haut.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).changeLanguage,
      icon: const Icon(Icons.translate),
      onPressed: () => showLanguageSheet(context),
    );
  }
}

Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => const _LanguageSheet(),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(localeProvider);
    final options = {
      const Locale('fr'): l10n.languageFrench,
      const Locale('ar'): l10n.languageArabic,
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.language, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final entry in options.entries)
              ListTile(
                minTileHeight: 52,
                title: Text(entry.value),
                trailing: entry.key == current
                    ? Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  ref.read(localeProvider.notifier).set(entry.key);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
