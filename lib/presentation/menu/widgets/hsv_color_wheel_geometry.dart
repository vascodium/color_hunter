import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/extensions/color_extensions.dart';
import '../../../domain/entities/color_entity.dart';

// A vertex projected into HSV wheel space.
class HsvWheelVertex {
  // Creates a wheel vertex description.
  const HsvWheelVertex({
    required this.color,
    required this.hsv,
    required this.position,
    required this.angleRadians,
  });

  // The underlying colour entity.
  final ColorEntity color;

  // The HSV interpretation of the colour.
  final HSVColor hsv;

  // The point on the wheel.
  final Offset position;

  // The vertex angle in radians, used for stable ordering.
  final double angleRadians;
}

// Converts a hue value in degrees to the wheel's radians.
//
// The wheel follows standard HSV layout where red is at the right edge,
// green is in the upper-left quadrant, and blue is in the lower-left quadrant.
double hueToRadians(double hueDegrees) {
  return hueDegrees * math.pi / 180;
}

// Converts unlocked colours into wheel vertices.
List<HsvWheelVertex> buildWheelVertices({
  required List<ColorEntity> colors,
  required Size size,
  double padding = 18,
}) {
  if (colors.isEmpty) {
    return const [];
  }

  final shortestSide = math.min(size.width, size.height);
  final radius = math.max(0.0, shortestSide / 2 - padding);
  final center = Offset(size.width / 2, size.height / 2);

  final vertices = colors.map((color) {
    final hsv = color.flutterColor.toHsvColor();
    final angleRadians = hueToRadians(hsv.hue);
    final distance = radius * hsv.saturation.clamp(0.0, 1.0);
    final position = Offset(
      center.dx + math.cos(angleRadians) * distance,
      center.dy + math.sin(angleRadians) * distance,
    );

    return HsvWheelVertex(
      color: color,
      hsv: hsv,
      position: position,
      angleRadians: angleRadians,
    );
  }).toList();

  vertices.sort((a, b) {
    final angleComparison = a.angleRadians.compareTo(b.angleRadians);
    if (angleComparison != 0) {
      return angleComparison;
    }

    final saturationComparison = b.hsv.saturation.compareTo(a.hsv.saturation);
    if (saturationComparison != 0) {
      return saturationComparison;
    }

    return a.color.id.compareTo(b.color.id);
  });
  return vertices;
}

// Returns whether the wheel should switch to grayscale mode.
bool shouldRenderGrayscaleWheel(List<ColorEntity> unlockedColors) {
  return unlockedColors.isEmpty;
}

// Builds a closed path through the supplied vertices.
Path buildWheelPolygonPath(List<HsvWheelVertex> vertices) {
  if (vertices.isEmpty) {
    return Path();
  }

  return buildSurroundingPolygonPath(vertices);
}

// Builds a smooth closed polygon that surrounds the supplied vertices.
//
// The unlocked color markers remain at their original positions, while the
// polygon itself is expanded away from the centroid so it visually encloses
// them instead of sitting directly on top of them.
Path buildSurroundingPolygonPath(
  List<HsvWheelVertex> vertices, {
  double outwardPadding = 18,
  double smoothing = 0.18,
}) {
  if (vertices.isEmpty) {
    return Path();
  }

  final anchorPoints = vertices.map((vertex) => vertex.position).toList();
  final surroundingPoints = inflatePointsAwayFromCentroid(
    anchorPoints,
    outwardPadding: outwardPadding,
  );

  return buildSmoothedClosedPath(
    surroundingPoints,
    smoothing: smoothing,
  );
}

// Expands points away from their centroid by a fixed amount.
List<Offset> inflatePointsAwayFromCentroid(
  List<Offset> points, {
  double outwardPadding = 18,
}) {
  final centroid = _computeCentroid(points);
  return points.map((point) {
    final direction = point - centroid;
    final distance = direction.distance;

    if (distance == 0) {
      return point.translate(0, -outwardPadding);
    }

    final scale = (distance + outwardPadding) / distance;
    return centroid + direction * scale;
  }).toList();
}

// Builds a smooth closed path through a set of anchor points.
//
// The anchors remain fixed in place, while the curve between them is rounded
// to reduce the jagged appearance that a raw polygon can create.
Path buildSmoothedClosedPath(
  List<Offset> points, {
  double smoothing = 0.18,
}) {
  final path = Path();
  if (points.isEmpty) {
    return path;
  }
  if (points.length == 1) {
    path.addOval(Rect.fromCircle(center: points.first, radius: 1));
    return path;
  }
  if (points.length == 2) {
    path.moveTo(points.first.dx, points.first.dy);
    path.lineTo(points[1].dx, points[1].dy);
    return path;
  }

  final lastIndex = points.length - 1;
  path.moveTo(points.first.dx, points.first.dy);

  for (var i = 0; i <= lastIndex; i++) {
    final current = points[i];
    final previous = points[(i - 1) < 0 ? lastIndex : i - 1];
    final next = points[(i + 1) > lastIndex ? 0 : i + 1];
    final nextNext = points[(i + 2) > lastIndex ? (i + 2) - points.length : i + 2];

    final control1 = Offset(
      current.dx + (next.dx - previous.dx) * smoothing,
      current.dy + (next.dy - previous.dy) * smoothing,
    );
    final control2 = Offset(
      next.dx - (nextNext.dx - current.dx) * smoothing,
      next.dy - (nextNext.dy - current.dy) * smoothing,
    );

    path.cubicTo(
      control1.dx,
      control1.dy,
      control2.dx,
      control2.dy,
      next.dx,
      next.dy,
    );
  }

  path.close();
  return path;
}

Offset _computeCentroid(List<Offset> points) {
  if (points.isEmpty) {
    return Offset.zero;
  }

  var sumX = 0.0;
  var sumY = 0.0;
  for (final point in points) {
    sumX += point.dx;
    sumY += point.dy;
  }

  return Offset(sumX / points.length, sumY / points.length);
}
