import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Offline photo quality risk checks. These are screening signals, not proof
/// that a photo is forged. Flagged reports remain visible for human review.
class PhotoRiskScreening {
  static const pending = 'Pending review';
  static const suspicious = 'Suspicious';
  static const noPhoto = 'Not provided';

  static ({String status, String note}) assess(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) {
      return (status: noPhoto, note: 'No live photo was attached.');
    }
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      return (status: suspicious, note: 'Image could not be decoded.');
    }

    final shortSide =
        decoded.width < decoded.height ? decoded.width : decoded.height;
    if (shortSide < 240) {
      return (
        status: suspicious,
        note: 'Very low image resolution; please review manually.'
      );
    }

    // Sample a coarse grid to find near-blank or fully dark captures.
    var samples = 0;
    var veryDark = 0;
    var veryBright = 0;
    final stepX = (decoded.width ~/ 24).clamp(1, decoded.width).toInt();
    final stepY = (decoded.height ~/ 24).clamp(1, decoded.height).toInt();
    for (var y = 0; y < decoded.height; y += stepY) {
      for (var x = 0; x < decoded.width; x += stepX) {
        final p = decoded.getPixel(x, y);
        final luminance = .2126 * p.r + .7152 * p.g + .0722 * p.b;
        if (luminance < 12) veryDark++;
        if (luminance > 248) veryBright++;
        samples++;
      }
    }
    if (samples > 0 &&
        (veryDark / samples > .985 || veryBright / samples > .985)) {
      return (
        status: suspicious,
        note: 'Photo is almost entirely dark or blank; please review manually.'
      );
    }
    return (
      status: pending,
      note: 'Automated screening found no basic image issue.'
    );
  }
}
