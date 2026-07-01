import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/entities/color_entity.dart';
import '../../../services/gyro_service.dart';
import 'hsv_color_wheel_painter.dart';

// Passive HSV color-wheel visualization for the home screen.
class HsvColorWheelWidget extends StatefulWidget {
  // Creates an HSV wheel from the unlocked colour entities.
  const HsvColorWheelWidget({
    super.key,
    required this.gyroService,
    required this.unlockedColors,
    this.maxDiameter = 320,
  });

  // Motion service that drives the rotation angle.
  final GyroService gyroService;

  // Colors that define the polygon overlay.
  final List<ColorEntity> unlockedColors;

  // Largest allowed rendered size.
  final double maxDiameter;

  @override
  State<HsvColorWheelWidget> createState() => _HsvColorWheelWidgetState();
}

class _HsvColorWheelWidgetState extends State<HsvColorWheelWidget> {
  final Map<int, Future<ui.Image>> _imageCache = {};

  Future<ui.Image> _wheelImageForSize(int imageSize) {
    return _imageCache.putIfAbsent(imageSize, () => _generateWheelImage(imageSize));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : widget.maxDiameter;
        final diameter = math.min(availableWidth, widget.maxDiameter).toDouble();
        final pixelRatio = MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
        final imageSize = math.max(1, (diameter * pixelRatio).round());

        return Center(
          child: SizedBox(
            width: diameter,
            height: diameter,
            child: AnimatedBuilder(
              animation: widget.gyroService,
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: FutureBuilder<ui.Image>(
                      future: _wheelImageForSize(imageSize),
                      builder: (context, snapshot) {
                        return CustomPaint(
                          painter: HsvColorWheelPainter(
                            backgroundImage: snapshot.data,
                            unlockedColors: widget.unlockedColors,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              builder: (context, child) {
                return Transform.rotate(
                  angle: widget.gyroService.rotationAngle,
                  child: child,
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<ui.Image> _generateWheelImage(int size) {
    final pixels = Uint8List(size * size * 4);
    final center = (size - 1) / 2.0;
    final radius = center;

    for (var y = 0; y < size; y++) {
      for (var x = 0; x < size; x++) {
        final dx = x - center;
        final dy = y - center;
        final distance = math.sqrt(dx * dx + dy * dy);
        final index = (y * size + x) * 4;

        if (distance > radius) {
          pixels[index + 3] = 0;
          continue;
        }

        final angle = math.atan2(dy, dx);
        final hue = (angle * 180 / math.pi + 360) % 360;
        final saturation = (distance / radius).clamp(0.0, 1.0);
        final rgb = hsvToRgb(hue, saturation, 1.0);

        pixels[index] = rgb.$1;
        pixels[index + 1] = rgb.$2;
        pixels[index + 2] = rgb.$3;
        pixels[index + 3] = 255;
      }
    }

    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      size,
      size,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );

    return completer.future;
  }
}
