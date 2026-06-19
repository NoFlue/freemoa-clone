import 'dart:typed_data';

class PickedProfileImage {
  const PickedProfileImage({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

Future<PickedProfileImage?> pickProfileImage() async {
  return null;
}
