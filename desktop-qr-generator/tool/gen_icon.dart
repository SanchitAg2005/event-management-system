// ignore_for_file: avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('assets/brand/event_logo.png');
  if (!file.existsSync()) {
    print('Logo file not found');
    return;
  }
  final bytes = file.readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) {
    print('Failed to decode image');
    return;
  }

  // Create standard icon sizes (16, 32, 48, 64, 128, 256)
  final sizes = [16, 32, 48, 64, 128, 256];
  final images = sizes.map((s) => img.copyResize(image, width: s, height: s)).toList();

  final encoder = img.IcoEncoder();
  final icoBytes = encoder.encodeImages(images);
  final targetIco = File('windows/runner/resources/app_icon.ico');
  targetIco.writeAsBytesSync(icoBytes);
  print('App icon successfully generated at ${targetIco.path}');
}
