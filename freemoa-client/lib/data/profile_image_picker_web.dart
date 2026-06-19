// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

class PickedProfileImage {
  const PickedProfileImage({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

Future<PickedProfileImage?> pickProfileImage() {
  final completer = Completer<PickedProfileImage?>();
  final input = html.FileUploadInputElement()
    ..accept = 'image/*'
    ..multiple = false;

  input.onChange.first.then((_) {
    final file = input.files?.first;
    if (file == null) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      return;
    }

    final reader = html.FileReader();
    reader.onError.first.then((_) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('이미지를 읽을 수 없습니다.'));
      }
    });
    reader.onLoad.first.then((_) {
      final result = reader.result;
      final bytes = switch (result) {
        ByteBuffer buffer => Uint8List.view(buffer),
        Uint8List list => list,
        _ => Uint8List(0),
      };

      if (!completer.isCompleted) {
        completer.complete(
          PickedProfileImage(bytes: bytes, filename: file.name),
        );
      }
    });
    reader.readAsArrayBuffer(file);
  });

  input.click();
  return completer.future.timeout(
    const Duration(minutes: 5),
    onTimeout: () => null,
  );
}
