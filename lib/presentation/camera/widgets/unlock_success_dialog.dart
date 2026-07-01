import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/color_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/color_card_widget.dart';
import '../../../domain/entities/color_entity.dart';

// Shows a celebratory dialog when the user unlocks one or more colors.
void showUnlockSuccessDialog(
  BuildContext context,
  List<ColorEntity> unlockedColors,
) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 16,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_outlined,
                  color: AppColors.onPrimaryContainer,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                AppStrings.colorUnlockedTitle,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                unlockedColors.length == 1
                    ? AppStrings.singleUnlockMessage
                    : '${AppStrings.multipleUnlockMessagePrefix}'
                        '${unlockedColors.length}'
                        '${AppStrings.multipleUnlockMessageSuffix}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 20),
              ...unlockedColors.map((color) {
                return ColorCardWidget(
                  item: color.copyWith(unlocked: true),
                  isExpandable: false,
                );
              }),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  AppStrings.awesomeButtonLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
