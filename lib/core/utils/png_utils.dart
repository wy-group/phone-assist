/// Parse width and height from a PNG's IHDR chunk header.
/// PNG layout: 8-byte signature, then the IHDR chunk at offset 8.
/// IHDR data starts at offset 16: 4 bytes width, 4 bytes height (big-endian).
(int, int)? parsePngDimensions(List<int> bytes) {
  if (bytes.length < 24) return null;
  // Verify PNG signature
  if (bytes[0] != 0x89 || bytes[1] != 0x50 || bytes[2] != 0x4E || bytes[3] != 0x47) {
    return null;
  }
  final w = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
  final h = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
  if (w <= 0 || h <= 0) return null;
  return (w, h);
}
