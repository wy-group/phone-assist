import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:phone_assist/core/utils/png_utils.dart';

/// Build the first 24 bytes of a PNG: signature + IHDR length/type + w/h.
Uint8List pngHeader(int width, int height) {
  final b = Uint8List(24);
  b.setRange(0, 8, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  final bd = ByteData.sublistView(b);
  bd.setUint32(8, 13); // IHDR data length
  b.setRange(12, 16, 'IHDR'.codeUnits);
  bd.setUint32(16, width); // big-endian
  bd.setUint32(20, height);
  return b;
}

void main() {
  group('parsePngDimensions', () {
    test('reads width and height from the IHDR chunk', () {
      expect(parsePngDimensions(pngHeader(1440, 3200)), (1440, 3200));
      expect(parsePngDimensions(pngHeader(1, 1)), (1, 1));
    });

    test('rejects non-PNG data', () {
      final notPng = Uint8List(24);
      expect(parsePngDimensions(notPng), isNull);
      expect(parsePngDimensions('adb: device offline'.codeUnits), isNull);
    });

    test('rejects short input', () {
      expect(parsePngDimensions([]), isNull);
      expect(parsePngDimensions(pngHeader(10, 10).sublist(0, 20)), isNull);
    });

    test('rejects zero dimensions', () {
      expect(parsePngDimensions(pngHeader(0, 100)), isNull);
      expect(parsePngDimensions(pngHeader(100, 0)), isNull);
    });
  });
}
