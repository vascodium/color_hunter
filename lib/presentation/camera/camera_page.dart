import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../domain/entities/color_entity.dart';
import 'camera_viewmodel.dart';
import 'widgets/camera_action_buttons.dart';
import 'widgets/camera_preview_area.dart';
import 'widgets/dominant_colors_panel.dart';
import 'widgets/unlock_success_dialog.dart';

// The main camera page where users snap photos to discover and unlock
// colours in the game, composes all relevant Widgets
class CameraPage extends StatefulWidget {
  // Creates a [CameraPage].
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late final CameraViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<CameraViewModel>();
    _viewModel.addListener(_onViewModelChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_viewModel.initCamera());
    });
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    unawaited(_viewModel.disposeCamera());
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    if (_viewModel.newlyUnlockedColors.isNotEmpty) {
      final unlocked = List<ColorEntity>.from(_viewModel.newlyUnlockedColors);
      _viewModel.clearNewlyUnlockedColors();
      showUnlockSuccessDialog(context, unlocked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppTopBar(
        title: AppStrings.cameraTitle,
        helpText: AppStrings.cameraHelpText,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, child) {
              return Column(
                children: [
                  const SizedBox(height: 16),
                  CameraPreviewArea(viewModel: _viewModel),
                  const SizedBox(height: 16),
                  DominantColorsPanel(
                    dominantColors: _viewModel.dominantColors,
                  ),
                  // Hint tooltip displayed between colours panel and buttons.
                  if (_viewModel.currentHint != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[200],
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            _viewModel.currentHint!,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  const Spacer(),
                  CameraActionButtons(
                    viewModel: _viewModel,
                    onHintPressed: _viewModel.showHint,
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
