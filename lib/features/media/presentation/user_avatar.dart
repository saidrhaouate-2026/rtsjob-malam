import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'media_providers.dart';

/// Photo de profil ronde ; l'initiale du nom si aucune photo.
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.radius = 22,
  });

  final String name;

  /// Chemin Storage (users/{uid}/…), ou null.
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final path = photoPath;
    final url = path == null || path.isEmpty
        ? ''
        : ref.watch(mediaUrlProvider(path)).value ?? '';
    final initial = Text(
      name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(),
      style: TextStyle(
        color: colors.primary,
        fontSize: radius * 0.8,
        fontWeight: FontWeight.w600,
      ),
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primary.withValues(alpha: 0.14),
      foregroundImage: url.isEmpty ? null : NetworkImage(url),
      onForegroundImageError: url.isEmpty ? null : (_, _) {},
      child: initial,
    );
  }
}

/// Demande « appareil photo » (true) ou « galerie » (false) ; null si annulé.
Future<bool?> askPhotoSource(
  BuildContext context, {
  String keyPrefix = 'photo',
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            key: Key('$keyPrefix-camera'),
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.takePhoto),
            onTap: () => Navigator.pop(ctx, true),
          ),
          ListTile(
            key: Key('$keyPrefix-gallery'),
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.chooseFromGallery),
            onTap: () => Navigator.pop(ctx, false),
          ),
        ],
      ),
    ),
  );
}
