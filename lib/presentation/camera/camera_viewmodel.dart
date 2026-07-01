import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/extensions/color_extensions.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/entities/color_entity.dart';
import '../../domain/repositories/color_repository_interface.dart';
import '../../services/hint_service.dart';
import '../../services/processing/color_extractor_service.dart';
import '../../services/processing/color_matching_service.dart';

// View-model that owns camera capture, color extraction, and unlock logic.
class CameraViewModel extends ChangeNotifier {
  final ColorRepositoryInterface _colorRepository;
  final ColorExtractorService _colorExtractorService;
  final ColorMatchingService _colorMatchingService;
  final HintService _hintService;
  Timer? _hintTimer;

  CameraViewModel(
    this._colorRepository,
    this._colorExtractorService,
    this._colorMatchingService,
    this._hintService,
  );

  CameraController? _cameraController;
  CameraController? get cameraController => _cameraController;

  bool _isCameraInitialized = false;
  bool get isCameraInitialized => _isCameraInitialized;

  String? _cameraError;
  String? get cameraError => _cameraError;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  String? _currentHint;
  String? get currentHint => _currentHint;

  List<Color> _dominantColors = [];
  List<Color> get dominantColors => _dominantColors;

  List<ColorEntity> _newlyUnlockedColors = [];
  List<ColorEntity> get newlyUnlockedColors => _newlyUnlockedColors;

  bool _hasPhysicalCamera = true;
  bool get hasPhysicalCamera => _hasPhysicalCamera;

  @override
  void dispose() {
    _hintTimer?.cancel();
    unawaited(_cameraController?.dispose());
    super.dispose();
  }

  // Shows a temporary hint about the next color to find.
  void showHint() {
    _hintTimer?.cancel();
    final lockedColors = _colorRepository.allColors.where((c) => !c.unlocked).toList();
    _currentHint = _hintService.getRandomHint(lockedColors);
    notifyListeners();

    _hintTimer = Timer(const Duration(seconds: 5), () {
      _currentHint = null;
      notifyListeners();
    });
  }

  // Initialises the device camera, if one is available.
  Future<void> initCamera() async {
    if (_isCameraInitialized) return;

    _isCameraInitialized = false;
    _cameraError = null;
    notifyListeners();

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _hasPhysicalCamera = false;
        _isCameraInitialized = true;
        notifyListeners();
        return;
      }

      _hasPhysicalCamera = true;
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      _isCameraInitialized = true;
      _cameraError = null;
    } catch (e) {
      _cameraError = '${AppStrings.cameraInitializationErrorPrefix}$e';
      _isCameraInitialized = false;
    }
    notifyListeners();
  }

  // Disposes the current camera controller and resets camera state.
  Future<void> disposeCamera() async {
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
    }
    _isCameraInitialized = false;
    _cameraError = null;
    notifyListeners();
  }

  // Clears the list of colors that were unlocked by the last capture.
  void clearNewlyUnlockedColors() {
    _newlyUnlockedColors = [];
    notifyListeners();
  }

  // Captures a photo or simulates a capture when no hardware camera exists.
  Future<void> snapPhoto() async {
    if (_isProcessing) return;

    _isProcessing = true;
    _newlyUnlockedColors = [];
    notifyListeners();

    try {
      if (_hasPhysicalCamera && _cameraController != null && _cameraController!.value.isInitialized) {
        final XFile xFile = await _cameraController!.takePicture();

        final directory = await getApplicationDocumentsDirectory();
        final photosDir = Directory('${directory.path}/unlocked_photos');
        if (!await photosDir.exists()) {
          await photosDir.create(recursive: true);
        }

        final String savedPath = '${photosDir.path}/photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final File savedFile = await File(xFile.path).copy(savedPath);

        final colorInts = await _colorExtractorService.extractDominantColors(savedFile, maxColors: 4);
        _dominantColors = colorInts.map((argb) => Color(argb)).toList();

        await _matchAndUnlockColors(savedPath);
      } else {
        await Future.delayed(const Duration(seconds: 1));

        final lockedColors = _colorRepository.allColors.where((c) => !c.unlocked).toList();
        if (lockedColors.isNotEmpty) {
          final random = Random();
          final selectedColor = lockedColors[random.nextInt(lockedColors.length)];

          final target = selectedColor.flutterColor;
          _dominantColors = [
            target,
            target.shiftedColor(redDelta: 30, greenDelta: 20, blueDelta: -30),
            target.shiftedColor(redDelta: -20, greenDelta: -40, blueDelta: 20),
            target.shiftedColor(redDelta: 50, greenDelta: 50, blueDelta: 50),
          ];

          await _colorRepository.unlockColor(selectedColor.id, "simulated_photo_${selectedColor.id}.jpg");
          _newlyUnlockedColors.add(selectedColor);
        } else {
          _dominantColors = List.generate(
            4,
            (_) => Color.fromARGB(
              255,
              Random().nextInt(256),
              Random().nextInt(256),
              Random().nextInt(256),
            ),
          );
        }
      }
    } catch (e) {
      _cameraError = '${AppStrings.cameraCaptureErrorPrefix}$e';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Matches extracted colors to the closest still-locked collection items.
  Future<void> _matchAndUnlockColors(String savedPath) async {
    final lockedColors = _colorRepository.allColors.where((c) => !c.unlocked).toList();
    
    final newlyUnlocked = _colorMatchingService.findMatches(
      extractedColors: _dominantColors,
      lockedColors: lockedColors,
    );

    for (final color in newlyUnlocked) {
      await _colorRepository.unlockColor(color.id, savedPath);
      _newlyUnlockedColors.add(color);
    }
  }
}
