import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_widgets.dart';
import '../data/media_services.dart';
import 'media_providers.dart';

/// Photos et vocal choisis dans le formulaire (fichiers sur le téléphone).
class MediaDraft {
  const MediaDraft({
    this.photos = const [],
    this.voicePath,
    this.voiceDuration = Duration.zero,
  });

  final List<String> photos;
  final String? voicePath;
  final Duration voiceDuration;

  bool get isEmpty => photos.isEmpty && voicePath == null;

  MediaDraft withPhotos(List<String> p) =>
      MediaDraft(photos: p, voicePath: voicePath, voiceDuration: voiceDuration);

  MediaDraft withVoice(String? path, Duration d) =>
      MediaDraft(photos: photos, voicePath: path, voiceDuration: d);
}

/// Saisie des photos (3 max) et du message vocal (60 s max).
class MediaInput extends ConsumerStatefulWidget {
  const MediaInput({super.key, required this.value, required this.onChanged});

  final MediaDraft value;
  final ValueChanged<MediaDraft> onChanged;

  @override
  ConsumerState<MediaInput> createState() => _MediaInputState();
}

class _MediaInputState extends ConsumerState<MediaInput> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;
  bool _recording = false;

  @override
  void dispose() {
    _timer?.cancel();
    if (_recording) ref.read(mediaCaptureProvider).cancelRecording();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final l10n = AppLocalizations.of(context);
    if (widget.value.photos.length >= maxPhotos) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.maxPhotosReached)));
      return;
    }
    final camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('photo-camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.pop(ctx, true),
            ),
            ListTile(
              key: const Key('photo-gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    );
    if (camera == null) return;
    final path = await ref.read(mediaCaptureProvider).pickPhoto(camera: camera);
    if (path == null || !mounted) return;
    widget.onChanged(widget.value.withPhotos([...widget.value.photos, path]));
  }

  Future<void> _startRecording() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(mediaCaptureProvider).startRecording();
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.micDenied)));
      return;
    }
    setState(() {
      _recording = true;
      _elapsed = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= maxVoiceDuration) _stopRecording();
    });
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    final path = await ref.read(mediaCaptureProvider).stopRecording();
    if (!mounted) return;
    setState(() => _recording = false);
    if (path != null) widget.onChanged(widget.value.withVoice(path, _elapsed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final v = widget.value;

    Widget tile({
      required Key key,
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) => Expanded(
      child: OutlinedButton.icon(
        key: key,
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (v.photos.isNotEmpty) ...[
          SizedBox(
            height: 88,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < v.photos.length; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusSmall,
                          ),
                          child: Image.file(
                            File(v.photos[i]),
                            key: Key('draft-photo-$i'),
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 88,
                              height: 88,
                              color: colors.outline,
                              child: const Icon(Icons.image_outlined),
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          top: 2,
                          end: 2,
                          child: InkWell(
                            key: Key('remove-photo-$i'),
                            onTap: () => widget.onChanged(
                              v.withPhotos([...v.photos]..removeAt(i)),
                            ),
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: Colors.black54,
                              child: Icon(
                                Icons.close,
                                size: 16,
                                semanticLabel: l10n.removeMedia,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_recording)
          Container(
            key: const Key('recording-bar'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: colors.error.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppSizes.radius),
            ),
            child: Row(
              children: [
                Icon(Icons.fiber_manual_record, color: colors.error, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.recordingVoice(
                      '${formatCountdown(_elapsed)} / '
                      '${formatCountdown(maxVoiceDuration)}',
                    ),
                    style: text.bodyMedium,
                  ),
                ),
                TextButton.icon(
                  key: const Key('stop-recording'),
                  onPressed: _stopRecording,
                  icon: const Icon(Icons.stop),
                  label: Text(l10n.stopRecording),
                ),
              ],
            ),
          )
        else if (v.voicePath != null)
          Row(
            children: [
              VoiceButton(localPath: v.voicePath),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.voiceRecorded(formatCountdown(v.voiceDuration)),
                  style: text.bodyMedium,
                ),
              ),
              IconButton(
                key: const Key('remove-voice'),
                tooltip: l10n.removeMedia,
                onPressed: () =>
                    widget.onChanged(v.withVoice(null, Duration.zero)),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            tile(
              key: const Key('add-photo'),
              icon: Icons.photo_camera_outlined,
              label: l10n.addPhoto,
              onTap: _addPhoto,
            ),
            const SizedBox(width: 10),
            tile(
              key: const Key('record-voice'),
              icon: Icons.mic_none,
              label: l10n.recordVoice,
              onTap: _recording || v.voicePath != null
                  ? () {}
                  : _startRecording,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.mediaHint,
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Bouton ▶ Écouter : fichier local (avant envoi) ou fichier Storage.
class VoiceButton extends ConsumerStatefulWidget {
  const VoiceButton({super.key, this.localPath, this.storagePath});

  final String? localPath;
  final String? storagePath;

  @override
  ConsumerState<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends ConsumerState<VoiceButton> {
  AudioPlayer? _player;
  bool _playing = false;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    // Le lecteur n'est créé qu'au premier appui.
    final p = _player ??= AudioPlayer()
      ..onPlayerComplete.listen((_) {
        if (mounted) setState(() => _playing = false);
      });
    if (_playing) {
      await p.pause();
      setState(() => _playing = false);
      return;
    }
    final Source source;
    if (widget.localPath != null) {
      source = DeviceFileSource(widget.localPath!);
    } else {
      final url = await ref.read(mediaUrlProvider(widget.storagePath!).future);
      if (url.isEmpty) return;
      source = UrlSource(url);
    }
    await p.play(source);
    if (mounted) setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton.filledTonal(
      key: const Key('play-voice'),
      tooltip: _playing ? l10n.pauseVoice : l10n.playVoice,
      onPressed: _toggle,
      icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
    );
  }
}

/// Photos et vocal d'une demande envoyée (artisan, client, admin).
class RequestMediaView extends ConsumerWidget {
  const RequestMediaView({super.key, required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    if (request.photos.isEmpty && request.voicePath == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (request.photos.isNotEmpty)
            SizedBox(
              height: 72,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final path in request.photos)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: _RemotePhoto(path: path),
                    ),
                ],
              ),
            ),
          if (request.voicePath != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                VoiceButton(storagePath: request.voicePath),
                const SizedBox(width: 8),
                Text(l10n.recordVoice, style: text.bodyMedium),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RemotePhoto extends ConsumerWidget {
  const _RemotePhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final url = ref.watch(mediaUrlProvider(path)).value ?? '';
    final placeholder = Container(
      width: 72,
      height: 72,
      color: colors.outline,
      child: const Icon(Icons.image_outlined),
    );
    return InkWell(
      key: Key('photo-$path'),
      onTap: url.isEmpty
          ? null
          : () => showDialog<void>(
              context: context,
              builder: (_) => Dialog(
                insetPadding: const EdgeInsets.all(12),
                child: InteractiveViewer(child: Image.network(url)),
              ),
            ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        child: url.isEmpty
            ? placeholder
            : Image.network(
                url,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
