import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// iOS / Android / bureau : ouvre la boîte « Enregistrer sous ».
/// Renvoie false si l'utilisateur annule.
Future<bool> saveBytes(String name, Uint8List bytes) async {
  final path = await FilePicker.platform.saveFile(
    dialogTitle: 'Enregistrer $name',
    fileName: name,
    bytes: bytes,
  );
  if (path == null) return false;
  // Sur ordinateur, file_picker renvoie seulement le chemin choisi.
  if (!Platform.isAndroid && !Platform.isIOS) {
    await File(path).writeAsBytes(bytes, flush: true);
  }
  return true;
}
