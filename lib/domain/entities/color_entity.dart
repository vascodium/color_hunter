class ColorEntity {
  final String id;
  final String hex;
  final String name;
  final String hint; // A short descriptive hint to help the player find this colour.
  
  final bool unlocked;
  final String? imagePath; // File-system path to the photo used to unlock this colour.
  final DateTime? dateUnlocked;

  const ColorEntity({
    required this.id,
    required this.hex,
    required this.name,
    required this.hint,
    required this.unlocked,
    this.imagePath,
    this.dateUnlocked,
  });

  ColorEntity copyWith({
    String? id,
    String? hex,
    String? name,
    String? hint,
    bool? unlocked,
    String? imagePath,
    DateTime? dateUnlocked,
  }) {
    return ColorEntity(
      id: id ?? this.id,
      hex: hex ?? this.hex,
      name: name ?? this.name,
      hint: hint ?? this.hint,
      unlocked: unlocked ?? this.unlocked,
      imagePath: imagePath ?? this.imagePath,
      dateUnlocked: dateUnlocked ?? this.dateUnlocked,
    );
  }

  // Serialises this entity to a JSON-compatible [Map].
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hex': hex,
      'name': name,
      'hint': hint,
      'unlocked': unlocked,
      'imagePath': imagePath,
      'dateUnlocked': dateUnlocked?.toIso8601String(),
    };
  }

  // Deserialises a [ColorEntity] from a JSON [Map].
  factory ColorEntity.fromJson(Map<String, dynamic> json) {
    return ColorEntity(
      id: json['id'] as String,
      hex: json['hex'] as String,
      name: json['name'] as String,
      hint: json['hint'] as String,
      unlocked: json['unlocked'] as bool? ?? false,
      imagePath: json['imagePath'] as String?,
      dateUnlocked: json['dateUnlocked'] != null ? DateTime.parse(json['dateUnlocked'] as String) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ColorEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'ColorEntity(id: $id, name: $name, unlocked: $unlocked)';
}
