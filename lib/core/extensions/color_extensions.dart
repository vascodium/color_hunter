import 'package:flutter/material.dart';

import '../../domain/entities/color_entity.dart';

// Parses a hex string into a Flutter [Color].
extension HexStringColorParsing on String {
  Color toFlutterColor() {
    final hexCode = replaceAll('#', '');
    if (hexCode.length == 6) {
      return Color(int.parse('FF$hexCode', radix: 16));
    }
    if (hexCode.length == 8) {
      return Color(int.parse(hexCode, radix: 16));
    }
    return const Color(0xFF000000);
  }
}

// Color helpers shared by the UI and view-model layers.
extension ColorEntityFlutterColor on ColorEntity {
  Color get flutterColor {
    return hex.toFlutterColor();
  }
}

// RGB channel accessors for Flutter [Color].
extension ColorChannelValues on Color {
  // 8-bit integer.
  int get redVal => (r * 255).round().clamp(0, 255);
  int get greenVal => (g * 255).round().clamp(0, 255);
  int get blueVal => (b * 255).round().clamp(0, 255);

  // Converts this color into HSV space using explicit RGB channels.
  HSVColor toHsvColor() {
    final red = redVal / 255.0;
    final green = greenVal / 255.0;
    final blue = blueVal / 255.0;

    final maxChannel = [red, green, blue].reduce((a, b) => a > b ? a : b);
    final minChannel = [red, green, blue].reduce((a, b) => a < b ? a : b);
    final delta = maxChannel - minChannel;

    double hue = 0.0;
    if (delta != 0) {
      if (maxChannel == red) {
        hue = 60 * ((green - blue) / delta);
      } else if (maxChannel == green) {
        hue = 60 * (((blue - red) / delta) + 2);
      } else {
        hue = 60 * (((red - green) / delta) + 4);
      }
    }

    if (hue < 0) {
      hue += 360;
    }

    final saturation = maxChannel == 0 ? 0.0 : delta / maxChannel;
    return HSVColor.fromAHSV(1, hue, saturation, maxChannel);
  }

  // Returns a new color with shifted RGB channels.
  Color shiftedColor({
    required int redDelta,
    required int greenDelta,
    required int blueDelta,
  }) {
    return Color.fromARGB(
      255,
      (redVal + redDelta) % 256,
      (greenVal + greenDelta) % 256,
      (blueVal + blueDelta) % 256,
    );
  }
}
