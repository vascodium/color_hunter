import 'package:flutter/foundation.dart';

import '../../domain/entities/color_entity.dart';
import '../../domain/repositories/color_repository_interface.dart';

// View-model that provides high-level collection statistics for the home page.
class HomePageViewModel extends ChangeNotifier {
  final ColorRepositoryInterface _colorRepository;

  // Creates a [HomePageViewModel] backed by the given [colorRepository].
  HomePageViewModel(ColorRepositoryInterface colorRepository)
      : _colorRepository = colorRepository {
    _colorRepository.addListener(_calculateStats);
    _calculateStats();
  }

  int _totalColors = 0;
  int _unlockedColors = 0;
  List<ColorEntity> _unlockedColorEntities = [];

  int get totalColors => _totalColors;
  int get unlockedColors => _unlockedColors;
  
  List<ColorEntity> get unlockedColorEntities =>
      List.unmodifiable(_unlockedColorEntities);

  List<ColorEntity> get allColorEntities => List.unmodifiable(_colorRepository.allColors);

  double get completionPercentage =>
      _totalColors == 0 ? 0 : _unlockedColors / _totalColors;

  void _calculateStats() {
    final colors = _colorRepository.allColors;
    _totalColors = colors.length;
    _unlockedColorEntities = colors.where((c) => c.unlocked).toList();
    _unlockedColors = _unlockedColorEntities.length;
    notifyListeners();
  }

  void refresh() {
    _calculateStats();
  }

  @override
  void dispose() {
    _colorRepository.removeListener(_calculateStats);
    super.dispose();
  }
}
