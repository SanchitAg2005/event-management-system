// ignore_for_file: avoid_print
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final image = img.Image(width: 256, height: 256, numChannels: 4);
  img.fillCircle(image, x: 128, y: 128, radius: 110, color: img.ColorRgba8(79, 70, 229, 255));
  img.fillCircle(image, x: 128, y: 128, radius: 80, color: img.ColorRgba8(255, 255, 255, 255));
  img.fillCircle(image, x: 128, y: 128, radius: 50, color: img.ColorRgba8(6, 182, 212, 255));

  final bytes = img.encodePng(image);
  final file = File('assets/brand/event_logo.png');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
  print('Logo created at ${file.path}');
}
