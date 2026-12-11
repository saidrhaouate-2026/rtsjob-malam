import 'dart:async';
import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Photos et enregistrement vocal sur le téléphone.
abstract class MediaCapture {
  /// Photo prise (appareil) ou choisie (galerie) ; chemin du fichier ou null.
  Future<String?> pickPhoto({required bool camera});

  /// Démarre l'enregistrement ; faux si le micro est refusé.
  Future<bool> startRecording();

  /// Arrête et renvoie le chemin du fichier audio.
  Future<String?> stopRecording();

  Future<void> cancelRecording();
}

class DeviceMediaCapture implements MediaCapture {
  final _picker = ImagePicker();
  AudioRecorder? _recorder;

  @override
  Future<String?> pickPhoto({required bool camera}) async {
    final x = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      // Photos réduites : envoi rapide, même en 3G.
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 70,
    );
    return x?.path;
  }

  @override
  Future<bool> startRecording() async {
    final r = _recorder ??= AudioRecorder();
    if (!await r.hasPermission()) return false;
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/vocal_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await r.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000),
      path: path,
    );
    return true;
  }

  @override
  Future<String?> stopRecording() async => _recorder?.stop();

  @override
  Future<void> cancelRecording() async => _recorder?.cancel();
}

/// Envoi et lecture des fichiers dans Firebase Storage.
abstract class MediaStorage {
  /// Envoie un fichier et renvoie son chemin (requests/{id}/{name}).
  Future<String> upload(
    String requestId,
    String name,
    String localPath,
    String contentType,
  );

  /// Photo de réalisation d'un artisan (artisans/{uid}/{name}).
  Future<String> uploadPortfolio(
    String artisanId,
    String name,
    String localPath,
  );

  /// Photo de profil (users/{uid}/{name}).
  Future<String> uploadAvatar(String uid, String name, String localPath);

  /// Capture jointe à « Signaler un problème » (feedback/{uid}/{name}).
  Future<String> uploadFeedback(String uid, String name, String localPath);

  /// Photo ou vocal d'une discussion (chats/{requestId}/{artisanId}/{name}).
  Future<String> uploadChat(
    String requestId,
    String artisanId,
    String name,
    String localPath,
    String contentType,
  );

  /// Adresse de lecture (vérifiée par les règles Storage).
  Future<String> downloadUrl(String path);
}

class FirebaseMediaStorage implements MediaStorage {
  FirebaseMediaStorage(this._storage);

  final FirebaseStorage _storage;

  @override
  Future<String> upload(
    String requestId,
    String name,
    String localPath,
    String contentType,
  ) async {
    final path = 'requests/$requestId/$name';
    await _storage
        .ref(path)
        .putFile(File(localPath), SettableMetadata(contentType: contentType));
    return path;
  }

  @override
  Future<String> uploadPortfolio(
    String artisanId,
    String name,
    String localPath,
  ) async {
    final path = 'artisans/$artisanId/$name';
    await _storage
        .ref(path)
        .putFile(File(localPath), SettableMetadata(contentType: 'image/jpeg'));
    return path;
  }

  @override
  Future<String> uploadAvatar(String uid, String name, String localPath) async {
    final path = 'users/$uid/$name';
    await _storage
        .ref(path)
        .putFile(File(localPath), SettableMetadata(contentType: 'image/jpeg'));
    return path;
  }

  @override
  Future<String> uploadFeedback(
    String uid,
    String name,
    String localPath,
  ) async {
    final path = 'feedback/$uid/$name';
    await _storage
        .ref(path)
        .putFile(File(localPath), SettableMetadata(contentType: 'image/jpeg'));
    return path;
  }

  @override
  Future<String> uploadChat(
    String requestId,
    String artisanId,
    String name,
    String localPath,
    String contentType,
  ) async {
    final path = 'chats/$requestId/$artisanId/$name';
    await _storage
        .ref(path)
        .putFile(File(localPath), SettableMetadata(contentType: contentType));
    return path;
  }

  @override
  Future<String> downloadUrl(String path) =>
      _storage.ref(path).getDownloadURL();
}

/// Durée maximale du message vocal (CLAUDE.md : 60 s).
const maxVoiceDuration = Duration(seconds: 60);

/// Nombre maximal de photos par demande.
const maxPhotos = 3;
