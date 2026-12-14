import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';

const _maxFileBytes = 10 * 1024 * 1024;

Future<Uint8List?> pickProjectIcon(String title) async {
  final file = await FilePicker.pickFile(
    dialogTitle: title,
    type: FileType.custom,
    allowedExtensions: ['png', 'jpg', 'jpeg', 'webp', 'gif'],
  );
  if (file == null) return null;
  if ((file.lengthSync() ?? 0) > _maxFileBytes) throw const FormatException();
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in file.readAsByteStream()) {
    if (chunk.length > _maxFileBytes - bytes.length) {
      throw const FormatException();
    }
    bytes.add(chunk);
  }

  // Keep only a small, static thumbnail in the portable project snapshot.
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes.takeBytes());
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (width, height) {
      if (width * height > 36000000) throw const FormatException();
      final longest = width > height ? width : height;
      final scale = longest > projectIconSize ? projectIconSize / longest : 1.0;
      return ui.TargetImageSize(
        width: (width * scale).round().clamp(1, projectIconSize),
        height: (height * scale).round().clamp(1, projectIconSize),
      );
    },
  );
  try {
    final frame = await codec.getNextFrame();
    try {
      final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw const FormatException();
      return Uint8List.sublistView(png);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
