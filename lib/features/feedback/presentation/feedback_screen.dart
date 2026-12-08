import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/settings/app_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../media/presentation/media_providers.dart';
import '../domain/feedback.dart';
import 'feedback_providers.dart';

extension FeedbackKindText on FeedbackKind {
  String label(AppLocalizations l10n) => switch (this) {
    FeedbackKind.bug => l10n.feedbackBug,
    FeedbackKind.idea => l10n.feedbackIdea,
    FeedbackKind.other => l10n.feedbackOther,
  };
}

/// « Signaler un problème » : les testeurs décrivent un souci ou une idée,
/// avec une capture d'écran facultative. L'admin les lit dans son écran.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _message = TextEditingController();
  final _form = GlobalKey<FormState>();
  var _kind = FeedbackKind.bug;
  String? _photo; // fichier local choisi dans la galerie
  var _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final path = await ref.read(mediaCaptureProvider).pickPhoto(camera: false);
    if (path != null && mounted) setState(() => _photo = path);
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      String? photo;
      if (_photo != null) {
        photo = await ref
            .read(mediaStorageProvider)
            .uploadFeedback(
              uid,
              'capture_${DateTime.now().millisecondsSinceEpoch}.jpg',
              _photo!,
            );
      }
      await ref
          .read(feedbackRepositoryProvider)
          .send(
            fromUid: uid,
            kind: _kind,
            message: _message.text,
            photo: photo,
            appVersion: await ref.read(appVersionProvider.future),
            platform: kIsWeb ? 'web' : defaultTargetPlatform.name,
            role: ref.read(appModeProvider).name,
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.feedbackSent)));
      if (mounted) context.pop();
    } catch (e) {
      showErrorSnackBar(messenger, l10n.feedbackError, e);
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(l10n.feedbackIntro, style: text.bodyLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final k in FeedbackKind.values)
                    ChoiceChip(
                      key: Key('feedback-kind-${k.id}'),
                      label: Text(k.label(l10n)),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('feedback-message'),
                controller: _message,
                minLines: 5,
                maxLines: 10,
                maxLength: UserFeedback.maxLength,
                decoration: InputDecoration(
                  labelText: l10n.feedbackMessageLabel,
                  hintText: l10n.feedbackMessageHint,
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v ?? '').trim().length < UserFeedback.minLength
                    ? l10n.feedbackTooShort
                    : null,
              ),
              const SizedBox(height: 8),
              if (_photo == null)
                OutlinedButton.icon(
                  key: const Key('feedback-photo'),
                  onPressed: _sending ? null : _pickPhoto,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(l10n.feedbackAddScreenshot),
                )
              else
                ListTile(
                  key: const Key('feedback-photo-added'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.image_outlined),
                  title: Text(l10n.feedbackScreenshotAdded),
                  trailing: IconButton(
                    key: const Key('feedback-photo-remove'),
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: _sending
                        ? null
                        : () => setState(() => _photo = null),
                  ),
                ),
              Text(l10n.feedbackScreenshotHelp, style: text.bodySmall),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('feedback-send'),
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(l10n.feedbackSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
