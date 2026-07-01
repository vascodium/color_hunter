import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/color_entity.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../services/gyro_service.dart';
import 'widgets/hsv_color_wheel_widget.dart';
import 'home_page_viewmodel.dart';

// Main body of the home screen showing overall collection progress.
class HomePageContent extends StatelessWidget {
  const HomePageContent({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomePageViewModel>();
    final completionPercentage = viewModel.completionPercentage;
    final unlockedColorEntities = viewModel.unlockedColorEntities;
    final gyroService = context.read<GyroService>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AppTopBar(
        title: AppStrings.homeTitle,
        helpText: AppStrings.homeHelpText,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildCentralWheel(
                gyroService: gyroService,
                unlockedColorEntities: unlockedColorEntities,
              ),
              const Spacer(flex: 2),
              _buildProgressSection(
                completionPercentage: completionPercentage,
                unlockedColors: viewModel.unlockedColors,
                totalColors: viewModel.totalColors,
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCentralWheel({
    required GyroService gyroService,
    required List<ColorEntity> unlockedColorEntities,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: HsvColorWheelWidget(
        gyroService: gyroService,
        unlockedColors: unlockedColorEntities,
      ),
    );
  }

  Widget _buildProgressSection({
    required double completionPercentage,
    required int unlockedColors,
    required int totalColors,
  }) {
    final percentageLabel = '${(completionPercentage * 100).toStringAsFixed(0)}%'
        ' ${AppStrings.progressSuffix}';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Divider(color: Colors.grey.shade300),
        ),
        const SizedBox(height: 16),
        Text(
          percentageLabel,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$unlockedColors of $totalColors colors found',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _buildProgressBar(completionPercentage),
        ),
      ],
    );
  }

  Widget _buildProgressBar(double completionPercentage) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: completionPercentage,
        minHeight: 6,
        backgroundColor: AppColors.primaryContainer,
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.onPrimaryContainer),
      ),
    );
  }
}
