import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

// Owns gyroscope motion updates for the UI.
//
// The service listens to `gyroscopeEventStream()` and exposes a single
// rotation angle that widgets can consume without knowing anything about the
// sensor API.
class GyroService extends ChangeNotifier {
  // Creates a gyroscope-driven rotation service.
  GyroService({
    Stream<GyroscopeEvent> Function()? gyroscopeStreamFactory,
    DateTime Function()? nowProvider,
  })  : _gyroscopeStreamFactory = gyroscopeStreamFactory ?? gyroscopeEventStream,
        _nowProvider = nowProvider ?? DateTime.now {
    _startListening();
  }

  final Stream<GyroscopeEvent> Function() _gyroscopeStreamFactory;
  final DateTime Function() _nowProvider;

  StreamSubscription<GyroscopeEvent>? _subscription;
  DateTime? _lastSampleAt;
  double _rotationAngle = 0.0;
  double _smoothedAngularVelocity = 0.0;

  // The current rotation angle in radians.
  double get rotationAngle => _rotationAngle;

  void _startListening() {
    try {
      _subscription = _gyroscopeStreamFactory().listen(
        _handleGyroscopeEvent,
        onError: _handleStreamError,
        cancelOnError: true,
      );
    } catch (_) {
      _resetToIdle();
    }
  }

  void _handleGyroscopeEvent(GyroscopeEvent event) {
    final now = _nowProvider();
    final previousTimestamp = _lastSampleAt;
    _lastSampleAt = now;

    final deltaSeconds = previousTimestamp == null
        ? 0.0
        : (now.difference(previousTimestamp).inMicroseconds / Duration.microsecondsPerSecond)
            .clamp(0.0, 0.05)
            .toDouble();

    if (deltaSeconds <= 0) {
      return;
    }

    const maxAngularVelocity = 2.8;
    const smoothingFactor = 0.18;
    final targetAngularVelocity = (-event.z).clamp(-maxAngularVelocity, maxAngularVelocity);
    _smoothedAngularVelocity = lerpDouble(
          _smoothedAngularVelocity,
          targetAngularVelocity,
          smoothingFactor,
        ) ??
        targetAngularVelocity;

    final nextAngle = _rotationAngle + _smoothedAngularVelocity * deltaSeconds;
    final fullTurn = math.pi * 2;
    _rotationAngle = ((nextAngle % fullTurn) + fullTurn) % fullTurn;
    notifyListeners();
  }

  void _handleStreamError(Object error, StackTrace stackTrace) {
    _resetToIdle();
  }

  void _resetToIdle() {
    _subscription?.cancel();
    _subscription = null;
    _lastSampleAt = null;
    _rotationAngle = 0.0;
    _smoothedAngularVelocity = 0.0;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
