import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/extensions/color_extensions.dart';
import '../../../domain/entities/color_entity.dart';
import 'hsv_color_wheel_geometry.dart';

class HsvColorWheelPainter extends CustomPainter {
  HsvColorWheelPainter({
    required this.backgroundImage,
    required this.unlockedColors,
  });

  final ui.Image? backgroundImage;
  final List<ColorEntity> unlockedColors;

  static const List<double> _grayscaleMatrix = <double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2;
    if (radius <= 0) {
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final unlockedVertices = buildWheelVertices(colors: unlockedColors, size: size);
    final grayscaleMode = shouldRenderGrayscaleWheel(unlockedColors);

    if (grayscaleMode) {
      canvas.saveLayer(
        rect,
        Paint()..colorFilter = const ColorFilter.matrix(_grayscaleMatrix),
      );
      if (backgroundImage != null) {
        _drawBackground(canvas, size, rect);
      } else {
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = Colors.white,
        );
      }
      canvas.drawRect(
        rect,
        Paint()..color = Colors.black.withValues(alpha: 0.14),
      );
      canvas.restore();
      _drawEmptyState(canvas, center, radius);
    } else if (unlockedVertices.length >= 3) {
      if (backgroundImage != null) {
        _drawBackground(canvas, size, rect);
      } else {
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = Colors.white,
        );
      }

      final combinedPath = buildSurroundingPolygonPath(unlockedVertices);
      final outsidePath = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(rect)
        ..addPath(combinedPath, Offset.zero);

      canvas.saveLayer(
        rect,
        Paint()..colorFilter = const ColorFilter.matrix(_grayscaleMatrix),
      );
      canvas.clipPath(outsidePath);
      if (backgroundImage != null) {
        _drawBackground(canvas, size, rect);
      }
      canvas.drawRect(
        rect,
        Paint()..color = Colors.black.withValues(alpha: 0.18),
      );
      canvas.restore();

      canvas.drawPath(
        combinedPath,
        Paint()
          ..style = PaintingStyle.fill
          ..color = Colors.white.withValues(alpha: 0.03),
      );

      canvas.drawPath(
        combinedPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.75
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.92),
      );
    } else if (unlockedVertices.length == 2) {
      if (backgroundImage != null) {
        _drawBackground(canvas, size, rect);
      } else {
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = Colors.white,
        );
      }
      _drawTwoPointOverlay(canvas, unlockedVertices);
    } else if (unlockedVertices.length == 1) {
      if (backgroundImage != null) {
        _drawBackground(canvas, size, rect);
      } else {
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = Colors.white,
        );
      }
      _drawSinglePointOverlay(canvas, unlockedVertices.first);
    } else {
      if (backgroundImage != null) {
        _drawBackground(canvas, size, rect);
      } else {
        canvas.drawCircle(
          center,
          radius,
          Paint()..color = Colors.white,
        );
      }
      _drawEmptyState(canvas, center, radius);
    }

    _drawUnlockedMarkers(canvas, unlockedVertices);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = Colors.black.withValues(alpha: 0.10),
    );
  }

  void _drawBackground(Canvas canvas, Size size, Rect rect) {
    final image = backgroundImage!;
    final source = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, source, rect, Paint());
  }

  void _drawUnlockedMarkers(Canvas canvas, List<HsvWheelVertex> vertices) {
    for (final vertex in vertices) {
      _drawVertexMarker(canvas, vertex.position, vertex.color.flutterColor);
    }
  }

  void _drawTwoPointOverlay(Canvas canvas, List<HsvWheelVertex> vertices) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.75
      ..color = Colors.white.withValues(alpha: 0.92);

    canvas.drawLine(vertices[0].position, vertices[1].position, paint);
    for (final vertex in vertices) {
      _drawVertexMarker(canvas, vertex.position, vertex.color.flutterColor);
    }
  }

  void _drawSinglePointOverlay(Canvas canvas, HsvWheelVertex vertex) {
    _drawVertexMarker(canvas, vertex.position, vertex.color.flutterColor);
  }

  void _drawVertexMarker(Canvas canvas, Offset position, Color fillColor) {
    canvas.drawCircle(
      position,
      6.5,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      position,
      4.25,
      Paint()..color = fillColor,
    );
    canvas.drawCircle(
      position,
      4.25,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.black.withValues(alpha: 0.15),
    );
  }

  void _drawEmptyState(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius * 0.22,
      Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white.withValues(alpha: 0.50),
    );

    final painter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: 'Unlock colors\nto reveal the wheel',
        style: TextStyle(
          color: Colors.black.withValues(alpha: 0.55),
          fontSize: 13,
          height: 1.25,
          fontWeight: FontWeight.w600,
        ),
      ),
    )..layout(maxWidth: radius * 1.3);

    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant HsvColorWheelPainter oldDelegate) {
    if (!identical(oldDelegate.backgroundImage, backgroundImage)) {
      return true;
    }

    if (oldDelegate.unlockedColors.length != unlockedColors.length) {
      return true;
    }

    for (var i = 0; i < unlockedColors.length; i++) {
      final oldColor = oldDelegate.unlockedColors[i];
      final newColor = unlockedColors[i];
      if (oldColor.id != newColor.id ||
          oldColor.hex != newColor.hex ||
          oldColor.unlocked != newColor.unlocked) {
        return true;
      }
    }

    return false;
  }
}

// Converts HSV to an RGB triple.
//
// The returned values are in the `0..255` range.
(int, int, int) hsvToRgb(double hue, double saturation, double value) {
  final c = value * saturation;
  final x = c * (1 - ((hue / 60) % 2 - 1).abs());
  final m = value - c;

  double r = 0;
  double g = 0;
  double b = 0;

  if (hue >= 0 && hue < 60) {
    r = c;
    g = x;
  } else if (hue >= 60 && hue < 120) {
    r = x;
    g = c;
  } else if (hue >= 120 && hue < 180) {
    g = c;
    b = x;
  } else if (hue >= 180 && hue < 240) {
    g = x;
    b = c;
  } else if (hue >= 240 && hue < 300) {
    r = x;
    b = c;
  } else {
    r = c;
    b = x;
  }

  return (
    ((r + m) * 255).round().clamp(0, 255),
    ((g + m) * 255).round().clamp(0, 255),
    ((b + m) * 255).round().clamp(0, 255),
  );
}
