import 'dart:convert';
import 'dart:typed_data';

/// Encodeur ZIP minimal, sans compression (méthode « store »).
/// Les MP3/M4A/PDF sont déjà compressés : les recompresser ne ferait
/// gagner presque rien et ralentirait le téléphone.
class ZipStore {
  final _entries = <_Entry>[];

  void add(String name, Uint8List bytes) =>
      _entries.add(_Entry(utf8.encode(name), bytes, _crc32(bytes)));

  Uint8List encode() {
    final out = BytesBuilder(copy: false);
    final central = BytesBuilder(copy: false);
    final now = DateTime.now();
    final time = (now.hour << 11) | (now.minute << 5) | (now.second ~/ 2);
    final date = ((now.year - 1980) << 9) | (now.month << 5) | now.day;
    var offset = 0;

    for (final e in _entries) {
      final local = ByteData(30)
        ..setUint32(0, 0x04034b50, Endian.little)
        ..setUint16(4, 20, Endian.little)
        ..setUint16(6, 0x0800, Endian.little) // noms en UTF-8
        ..setUint16(8, 0, Endian.little) // store
        ..setUint16(10, time, Endian.little)
        ..setUint16(12, date, Endian.little)
        ..setUint32(14, e.crc, Endian.little)
        ..setUint32(18, e.bytes.length, Endian.little)
        ..setUint32(22, e.bytes.length, Endian.little)
        ..setUint16(26, e.name.length, Endian.little)
        ..setUint16(28, 0, Endian.little);
      out
        ..add(local.buffer.asUint8List())
        ..add(e.name)
        ..add(e.bytes);

      final dir = ByteData(46)
        ..setUint32(0, 0x02014b50, Endian.little)
        ..setUint16(4, 20, Endian.little)
        ..setUint16(6, 20, Endian.little)
        ..setUint16(8, 0x0800, Endian.little)
        ..setUint16(10, 0, Endian.little)
        ..setUint16(12, time, Endian.little)
        ..setUint16(14, date, Endian.little)
        ..setUint32(16, e.crc, Endian.little)
        ..setUint32(20, e.bytes.length, Endian.little)
        ..setUint32(24, e.bytes.length, Endian.little)
        ..setUint16(28, e.name.length, Endian.little)
        ..setUint32(42, offset, Endian.little);
      central
        ..add(dir.buffer.asUint8List())
        ..add(e.name);

      offset += 30 + e.name.length + e.bytes.length;
    }

    final centralBytes = central.takeBytes();
    final end = ByteData(22)
      ..setUint32(0, 0x06054b50, Endian.little)
      ..setUint16(8, _entries.length, Endian.little)
      ..setUint16(10, _entries.length, Endian.little)
      ..setUint32(12, centralBytes.length, Endian.little)
      ..setUint32(16, offset, Endian.little);
    out
      ..add(centralBytes)
      ..add(end.buffer.asUint8List());
    return out.takeBytes();
  }

  static final List<int> _table = List<int>.generate(256, (n) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
    }
    return c;
  });

  static int _crc32(Uint8List data) {
    var crc = 0xFFFFFFFF;
    for (final b in data) {
      crc = _table[(crc ^ b) & 0xFF] ^ (crc >>> 8);
    }
    return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
  }
}

class _Entry {
  _Entry(this.name, this.bytes, this.crc);
  final List<int> name;
  final Uint8List bytes;
  final int crc;
}
