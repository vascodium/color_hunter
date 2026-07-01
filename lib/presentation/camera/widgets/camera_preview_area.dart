import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../camera_viewmodel.dart';

// Displays the camera preview inside a dark, rounded container.
class CameraPreviewArea extends StatelessWidget {
  const CameraPreviewArea({super.key, required this.viewModel});

  // The camera view-model that owns camera lifecycle and state.
  final CameraViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              _buildCameraContent(),
              const _CameraOverlayCorners(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraContent() {
    if (viewModel.cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
              const SizedBox(height: 16),
              Text(
                viewModel.cameraError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => viewModel.initCamera(),
                icon: const Icon(Icons.refresh),
                label: const Text(AppStrings.retryButtonLabel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!viewModel.isCameraInitialized) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
            ),
            SizedBox(height: 16),
            Text(
              AppStrings.loadingCameraLabel,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (!viewModel.hasPhysicalCamera) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              size: 72,
              color: Colors.white38,
            ),
            const SizedBox(height: 12),
            const Text(
              AppStrings.simulationModeTitle,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              AppStrings.simulationModeDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ClipRect(
            child: OverflowBox(
              alignment: Alignment.center,
              child: FittedBox(
                fit: .fill,
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: CameraPreview(viewModel.cameraController!),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Four decorative corner brackets placed at the edges of the preview area.
class _CameraOverlayCorners extends StatelessWidget {
  const _CameraOverlayCorners();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 24,
          left: 24,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white54, width: 2.5),
                left: BorderSide(color: Colors.white54, width: 2.5),
              ),
            ),
          ),
        ),
        Positioned(
          top: 24,
          right: 24,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white54, width: 2.5),
                right: BorderSide(color: Colors.white54, width: 2.5),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 24,
          left: 24,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white54, width: 2.5),
                left: BorderSide(color: Colors.white54, width: 2.5),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 24,
          right: 24,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white54, width: 2.5),
                right: BorderSide(color: Colors.white54, width: 2.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
