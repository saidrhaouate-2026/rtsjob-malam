import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/chat.dart';
import 'chat_providers.dart';

/// Artisan : « Poser une question au client » (avec « Nouveau message »
/// quand le client a répondu).
class AskClientButton extends ConsumerWidget {
  const AskClientButton({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(authStateProvider).value;
    if (me == null) return const SizedBox.shrink();
    final thread = ref.watch(chatThreadProvider((requestId, me))).value;
    final unread = thread != null && thread.waitingFor(me);
    return TextButton.icon(
      key: Key('ask-$requestId'),
      onPressed: () => context.push(AppRoutes.artisanChat(requestId)),
      icon: Badge(
        isLabelVisible: unread,
        child: const Icon(Icons.chat_bubble_outline),
      ),
      label: Text(unread ? l10n.chatNew : l10n.askClient),
    );
  }
}

/// Client : discussions ouvertes par les artisans sur une demande.
class ChatThreadsSection extends ConsumerWidget {
  const ChatThreadsSection({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final me = ref.watch(authStateProvider).value;
    final threads = ref.watch(chatThreadsProvider(requestId)).value ?? const [];
    if (me == null || threads.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('chat-threads'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Text(l10n.chatSectionTitle, style: text.titleMedium),
        const SizedBox(height: 8),
        for (final t in threads)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              key: Key('chat-${t.artisanId}'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radius),
              ),
              leading: Badge(
                isLabelVisible: t.waitingFor(me),
                child: const Icon(Icons.chat_bubble_outline),
              ),
              title: Text(t.artisanName),
              subtitle: Text(
                _preview(l10n, t),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: t.waitingFor(me)
                  ? Text(
                      l10n.chatNew,
                      style: text.labelMedium?.copyWith(color: colors.primary),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: () =>
                  context.push(AppRoutes.clientChat(requestId, t.artisanId)),
            ),
          ),
      ],
    );
  }

  static String _preview(AppLocalizations l10n, ChatThread t) =>
      switch (t.lastKind) {
        ChatKind.photo => t.lastText.isEmpty ? l10n.chatPhoto : t.lastText,
        ChatKind.voice => l10n.chatVoice,
        ChatKind.text => t.lastText,
      };
}
