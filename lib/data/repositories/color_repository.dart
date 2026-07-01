import 'package:flutter/foundation.dart';

import '../../domain/entities/color_entity.dart';
import '../../domain/repositories/color_repository_interface.dart';
import '../datasources/seed_colors.dart';
import '../database/json_database.dart';

// JSON-backed repository for the collectible color catalog.
class ColorRepository extends ChangeNotifier implements ColorRepositoryInterface {
  final JsonDatabase _db;
  List<ColorEntity> _cachedColors = [];

  ColorRepository(this._db);

  @override
  Future<void> init() async {
    final data = await _db.load();
    if (data == null || data.isEmpty) {
      _cachedColors = List<ColorEntity>.from(seedColors);
      await save();
    } else {
      _cachedColors = data.map((json) => ColorEntity.fromJson(json as Map<String, dynamic>)).toList();
    }
    notifyListeners();
  }

  @override
  List<ColorEntity> get allColors => List.unmodifiable(_cachedColors);

  @override
  Future<void> save() async {
    final data = _cachedColors.map((e) => e.toJson()).toList();
    await _db.save(data);
  }

  @override
  Future<void> unlockColor(String id, String imagePath) async {
    final index = _cachedColors.indexWhere((c) => c.id == id);
    if (index != -1) {
      _cachedColors[index] = _cachedColors[index].copyWith(
        unlocked: true,
        imagePath: imagePath,
        dateUnlocked: DateTime.now(),
      );
      await save();
      notifyListeners();
    }
  }
}
