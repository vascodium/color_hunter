import 'package:flutter/foundation.dart';

import '../../domain/entities/color_entity.dart';
import '../../domain/repositories/color_repository_interface.dart';

// View-model that exposes the full list of colours for the list feature.
class ColorListViewModel extends ChangeNotifier {
  final ColorRepositoryInterface _colorRepository;

  // Creates a [ColorListViewModel] backed by the given [colorRepository].
  ColorListViewModel(ColorRepositoryInterface colorRepository)
      : _colorRepository = colorRepository {
    _colorRepository.addListener(_loadColors);
    _loadColors();
  }

  List<ColorEntity> _colors = [];

  // The current snapshot of all colours from the repository.
  List<ColorEntity> get colors => _colors;

  void _loadColors() {
    _colors = _colorRepository.allColors;
    notifyListeners();
  }

  void refresh() {
    _loadColors();
  }

  @override
  void dispose() {
    _colorRepository.removeListener(_loadColors);
    super.dispose();
  }
}
