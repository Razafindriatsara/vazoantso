import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

String _mime(String name) {
  final ext = name.toLowerCase().split('.').last;
  return switch (ext) {
    'pdf' => 'application/pdf',
    'zip' => 'application/zip',
    'mp3' => 'audio/mpeg',
    'm4a' => 'audio/mp4',
    'aac' => 'audio/aac',
    'wav' => 'audio/wav',
    'ogg' => 'audio/ogg',
    'flac' => 'audio/flac',
    _ => 'application/octet-stream',
  };
}

/// Web : déclenche le téléchargement du navigateur via un lien blob.
Future<bool> saveBytes(String name, Uint8List bytes) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: _mime(name)),
  );
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..style.display = 'none';
  web.document.body!.append(a);
  a.click();
  a.remove();
  // Laisse le temps au navigateur (Safari surtout) de lire le blob.
  Future.delayed(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
  return true;
}
