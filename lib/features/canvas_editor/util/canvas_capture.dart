import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:uuid/uuid.dart';

/// Flattens the canvas wrapped by [boundaryKey]'s [RepaintBoundary] into a PNG
/// and returns it in the exact shape the existing upload pipeline expects:
/// a [File] on mobile/desktop, or an [XFile] backed by bytes on web. The
/// result is passed straight to `StorageMethod().uploadImageToStorage(...)`,
/// which already branches on `File` vs `XFile`.
///
/// [pixelRatio] controls output resolution; 3.0 keeps overlays crisp on
/// high-density screens. Returns `null` if the boundary isn't ready.
Future<dynamic> captureCanvas(
  GlobalKey boundaryKey, {
  double pixelRatio = 3.0,
}) async {
  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) {
    return null;
  }

  final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
  final ByteData? byteData = await image.toByteData(
    format: ui.ImageByteFormat.png,
  );
  if (byteData == null) {
    return null;
  }
  final Uint8List bytes = byteData.buffer.asUint8List();
  final String name = '${const Uuid().v4()}.png';

  if (kIsWeb) {
    return XFile.fromData(
      bytes,
      mimeType: 'image/png',
      name: name,
    );
  }

  final file = File('${Directory.systemTemp.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}
