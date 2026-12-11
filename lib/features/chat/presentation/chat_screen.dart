import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../artisan/presentation/artisan_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../media/data/media_services.dart';
import '../../media/presentation/media_providers.dart';
import '../../media/presentation/media_widgets.dart';
import '../../media/presentation/user_avatar.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../requests/presentation/request_widgets.dart';
import '../domain/chat.dart';
import 'chat_providers.dart';

/// Discussion entre le client et un artisan à propos d'une demande :
/// texte, photos et messages vocaux.
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.requestId, this.artisanId});

  final String requestId;

  /// Artisan de la discussion (null : l'artisan connecté).
  final String? artisanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(authStateProvider).value;
    final artisan = artisanId ?? me;
    if (me == null || artisan == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ids = (requestId, artisan);
    final isArtisan = me == artisan;
    final request = ref.watch(requestProvider(requestId));
    final thread = ref.watch(chatThreadProvider(ids)).value;
    final messages = ref.watch(chatMessagesProvider(ids));

    // Nom de l'artisan : sa fiche (côté artisan) ou son offre (côté client).
    String artisanName;
    if (isArtisan) {
      artisanName = ref.watch(currentUserProvider).value?.name ?? '';
    } else {
      final offers = ref.watch(offersForRequestProvider(requestId)).value;
      artisanName =
          thread?.artisanName ??
          offers
              ?.where((o) => o.artisanId == artisan)
              .firstOrNull
              ?.artisanName ??
          '';
    }

    final r = request.value;
    final canWrite = r != null && _canWrite(r, me: me, artisanId: artisan);
    final title = isArtisan
        ? l10n.chatWithClient
        : l10n.chatWithArtisan(artisanName);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, overflow: TextOverflow.ellipsis),
            if (r != null)
              Text(
                r.trade.label(l10n),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: messages.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(child: Text(l10n.chatUnavailable)),
                data: (list) => list.isEmpty
                    ? _Empty(
                        text: isArtisan
                            ? l10n.chatEmptyArtisan
                            : l10n.chatEmptyClient,
                      )
                    : _MessageList(messages: list, me: me),
              ),
            ),
            if (request.isLoading)
              const SizedBox.shrink()
            else if (r == null)
              _Notice(text: l10n.chatUnavailable)
            else if (!canWrite)
              _Notice(text: l10n.chatClosed)
            else
              _Composer(
                thread: ChatThread(
                  requestId: requestId,
                  artisanId: artisan,
                  clientId: r.clientId,
                  artisanName: artisanName,
                ),
                me: me,
              ),
          ],
        ),
      ),
    );
  }

  /// Même logique que les règles Firestore : l'artisan écrit tant que la
  /// demande est ouverte (ou qu'il a été choisi) ; le client tant qu'elle
  /// est en cours.
  static bool _canWrite(
    ServiceRequest r, {
    required String me,
    required String artisanId,
  }) {
    const active = {
      RequestStatus.open,
      RequestStatus.assigned,
      RequestStatus.onTheWay,
      RequestStatus.onSite,
    };
    if (!active.contains(r.status)) return false;
    if (me == r.clientId) return true;
    return r.status == RequestStatus.open || r.assignedArtisanId == artisanId;
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 48,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              key: const Key('chat-empty'),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      key: const Key('chat-closed'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: colors.surfaceContainerHighest,
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.messages, required this.me});

  final List<ChatMessage> messages;
  final String me;

  @override
  Widget build(BuildContext context) {
    // Liste inversée : le dernier message reste en bas, près du clavier.
    return ListView.builder(
      key: const Key('chat-messages'),
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: messages.length,
      itemBuilder: (context, i) {
        final m = messages[messages.length - 1 - i];
        return _Bubble(message: m, mine: m.from == me);
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final m = message;
    final bg = mine ? colors.primary : colors.surfaceContainerHighest;
    final fg = mine ? colors.onPrimary : colors.onSurface;
    final time = m.createdAt;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        key: Key('msg-${m.id}'),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (m.photo != null) RemotePhoto(path: m.photo!, size: 180),
            if (m.voice != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VoiceButton(storagePath: m.voice),
                  const SizedBox(width: 6),
                  Text(
                    m.voiceSeconds == null
                        ? l10n.chatVoice
                        : formatCountdown(Duration(seconds: m.voiceSeconds!)),
                    style: text.bodyMedium?.copyWith(color: fg),
                  ),
                ],
              ),
            if (m.text != null)
              Padding(
                padding: EdgeInsets.only(
                  top: m.photo != null || m.voice != null ? 6 : 0,
                ),
                child: Text(
                  m.text!,
                  style: text.bodyLarge?.copyWith(color: fg),
                ),
              ),
            if (time != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  TimeOfDay.fromDateTime(time).format(context),
                  style: text.labelSmall?.copyWith(
                    color: fg.withValues(alpha: 0.7),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Zone d'écriture : texte, photo, message vocal (60 s au plus).
class _Composer extends ConsumerStatefulWidget {
  const _Composer({required this.thread, required this.me});

  final ChatThread thread;
  final String me;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  final _text = TextEditingController();
  bool _sending = false;
  bool _recording = false;
  Duration _elapsed = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_recording) ref.read(mediaCaptureProvider).cancelRecording();
    _text.dispose();
    super.dispose();
  }

  String get _stamp => DateTime.now().millisecondsSinceEpoch.toString();

  Future<void> _send({
    String? text,
    String? photo,
    String? voice,
    int? voiceSeconds,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await ref
          .read(chatRepositoryProvider)
          .send(
            widget.thread,
            from: widget.me,
            text: text,
            photo: photo,
            voice: voice,
            voiceSeconds: voiceSeconds,
          );
      if (text != null) _text.clear();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.chatSendError)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendText() async {
    final t = _text.text.trim();
    if (!ChatRules.isValid(text: t)) return;
    await _send(text: t);
  }

  Future<void> _sendPhoto() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final camera = await askPhotoSource(context, keyPrefix: 'chat-photo');
    if (camera == null) return;
    final local = await ref
        .read(mediaCaptureProvider)
        .pickPhoto(camera: camera);
    if (local == null || !mounted) return;
    setState(() => _sending = true);
    String path;
    try {
      path = await ref
          .read(mediaStorageProvider)
          .uploadChat(
            widget.thread.requestId,
            widget.thread.artisanId,
            'photo_$_stamp.jpg',
            local,
            'image/jpeg',
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.chatSendError)));
      if (mounted) setState(() => _sending = false);
      return;
    }
    await _send(photo: path);
  }

  Future<void> _startRecording() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(mediaCaptureProvider).startRecording();
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.micDenied)));
      return;
    }
    if (!mounted) return;
    setState(() {
      _recording = true;
      _elapsed = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= maxVoiceDuration) _stopAndSend();
    });
  }

  Future<void> _cancelRecording() async {
    _timer?.cancel();
    await ref.read(mediaCaptureProvider).cancelRecording();
    if (mounted) setState(() => _recording = false);
  }

  Future<void> _stopAndSend() async {
    _timer?.cancel();
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final seconds = _elapsed.inSeconds.clamp(1, maxVoiceDuration.inSeconds);
    final local = await ref.read(mediaCaptureProvider).stopRecording();
    if (!mounted) return;
    setState(() => _recording = false);
    if (local == null) return;
    setState(() => _sending = true);
    String path;
    try {
      path = await ref
          .read(mediaStorageProvider)
          .uploadChat(
            widget.thread.requestId,
            widget.thread.artisanId,
            'vocal_$_stamp.m4a',
            local,
            'audio/mp4',
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.chatSendError)));
      if (mounted) setState(() => _sending = false);
      return;
    }
    await _send(voice: path, voiceSeconds: seconds);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final hasText = _text.text.trim().isNotEmpty;

    final Widget content;
    if (_recording) {
      content = Row(
        children: [
          Icon(Icons.mic, color: colors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.recordingVoice(
                '${formatCountdown(_elapsed)} / '
                '${formatCountdown(maxVoiceDuration)}',
              ),
            ),
          ),
          IconButton(
            key: const Key('chat-voice-cancel'),
            tooltip: l10n.chatCancelVoice,
            onPressed: _cancelRecording,
            icon: const Icon(Icons.delete_outline),
          ),
          IconButton.filled(
            key: const Key('chat-voice-send'),
            tooltip: l10n.chatSendVoice,
            onPressed: _stopAndSend,
            icon: const Icon(Icons.send),
          ),
        ],
      );
    } else {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            key: const Key('chat-photo'),
            tooltip: l10n.chatAddPhoto,
            onPressed: _sending ? null : _sendPhoto,
            icon: const Icon(Icons.photo_camera_outlined),
          ),
          Expanded(
            child: TextField(
              key: const Key('chat-input'),
              controller: _text,
              minLines: 1,
              maxLines: 5,
              maxLength: ChatRules.maxText,
              buildCounter: (
                _, {
                required currentLength,
                required isFocused,
                maxLength,
              }) => null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.chatHint,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (_sending)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (hasText)
            IconButton.filled(
              key: const Key('chat-send'),
              tooltip: l10n.chatSend,
              onPressed: _sendText,
              icon: const Icon(Icons.send),
            )
          else
            IconButton.filledTonal(
              key: const Key('chat-voice'),
              tooltip: l10n.chatRecordVoice,
              onPressed: _startRecording,
              icon: const Icon(Icons.mic_none),
            ),
        ],
      );
    }
    return Material(
      color: colors.surface,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: content,
      ),
    );
  }
}
