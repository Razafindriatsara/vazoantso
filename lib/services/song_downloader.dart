import 'package:flutter/material.dart';

import '../models/song_folder.dart';
import 'file_download.dart';
import 'storage_service.dart';
import 'zip_store.dart';

/// Téléchargement des fichiers d'un chant : un fichier seul,
/// ou tout le chant dans une archive « titre.zip ».
class SongDownloader {
  SongDownloader._();

  static Future<void> downloadSlot(
      BuildContext context, SongFolder folder, SongSlot slot) async {
    final name = folder.fileNameFor(slot);
    if (name == null) return;
    await _run(context, 'Téléchargement…', () async {
      final bytes = await StorageService.instance.readBytes(folder, slot);
      if (bytes == null) throw StateError('Fichier introuvable.');
      return saveBytes(name, bytes);
    });
  }

  static Future<void> downloadFolder(
      BuildContext context, SongFolder folder) async {
    final slots = SongSlot.values.where(folder.hasFile).toList();
    if (slots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('« ${folder.title} » ne contient aucun fichier.')));
      return;
    }
    await _run(context, 'Préparation de « ${folder.title}.zip »…', () async {
      final zip = ZipStore();
      for (final slot in slots) {
        final bytes = await StorageService.instance.readBytes(folder, slot);
        if (bytes != null) {
          zip.add('${folder.title}/${folder.fileNameFor(slot)}', bytes);
        }
      }
      return saveBytes('${folder.title}.zip', zip.encode());
    });
  }

  static Future<void> _run(BuildContext context, String message,
      Future<bool> Function() task) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
    try {
      final saved = await task();
      navigator.pop();
      if (saved) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Téléchargement terminé.')));
      }
    } catch (e) {
      navigator.pop();
      messenger.showSnackBar(
          SnackBar(content: Text('Échec du téléchargement : $e')));
    }
  }
}
