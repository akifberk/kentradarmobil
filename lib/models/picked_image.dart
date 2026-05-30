import 'dart:typed_data';

/// Mobil ve web için ortak fotoğraf taşıyıcı (dosya yolu web'de çalışmaz).
class PickedImage {
  const PickedImage({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}
