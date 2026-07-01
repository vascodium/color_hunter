import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';

// A panel that displays up to four dominant colors extracted from the
// most recent photo capture.
class DominantColorsPanel extends StatelessWidget {
  const DominantColorsPanel({super.key, required this.dominantColors});

  // The list of dominant colours to display (0–4 entries).
  final List<Color> dominantColors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            const Text(
              AppStrings.dominantColorsLabel,
              style: TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(4, (index) {
                if (index < dominantColors.length) {
                  return _ColorSwatch(color: dominantColors[index]);
                } else {
                  return const _ColorSwatchPlaceholder();
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// A filled colour swatch with a rounded border.
class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color});

  // The colour to display.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black87, width: 2.5),
      ),
    );
  }
}

// An empty placeholder swatch displayed when no colour is available
// for the slot.
class _ColorSwatchPlaceholder extends StatelessWidget {
  const _ColorSwatchPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.placeholderSwatch,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black26, width: 2),
      ),
      child: const Center(
        child: Icon(Icons.palette_outlined, color: Colors.black38, size: 24),
      ),
    );
  }
}
