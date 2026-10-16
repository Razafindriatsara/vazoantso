// Enregistre des octets sur l'appareil sous un nom de fichier,
// selon la plateforme (téléchargement navigateur sur web,
// boîte « Enregistrer sous » sur mobile).
export 'file_download_io.dart' if (dart.library.js_interop) 'file_download_web.dart';
