import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/language_sheet.dart';

/// Présentation de Hand en 3 pages, au tout premier lancement :
/// publier sa demande, recevoir des offres, choisir et suivre l'artisan.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == 2) {
      widget.onDone();
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final slides = [
      (
        Icons.campaign_outlined,
        AppColors.clientAccent,
        l10n.intro1Title,
        l10n.intro1Body,
      ),
      (
        Icons.local_offer_outlined,
        AppColors.artisanAccent,
        l10n.intro2Title,
        l10n.intro2Body,
      ),
      (
        Icons.verified_user_outlined,
        AppColors.clientAccent,
        l10n.intro3Title,
        l10n.intro3Body,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 16),
          child: Center(child: AppLogo(size: 32)),
        ),
        actions: [
          const LanguageButton(),
          TextButton(
            key: const Key('intro-skip'),
            onPressed: widget.onDone,
            child: Text(l10n.introSkip),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PageView(
                key: const Key('intro-pages'),
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (final (icon, color, title, body) in slides)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 68, color: color),
                          ),
                          const SizedBox(height: 36),
                          Text(
                            title,
                            style: text.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            body,
                            style: text.bodyLarge?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? colors.primary : colors.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('intro-next'),
                  onPressed: _next,
                  child: Text(_index == 2 ? l10n.introStart : l10n.introNext),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
