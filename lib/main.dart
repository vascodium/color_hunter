import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/database/json_database.dart';
import 'data/repositories/color_repository.dart';
import 'presentation/camera/camera_viewmodel.dart';
import 'presentation/list/color_list_viewmodel.dart';
import 'presentation/menu/home_page_viewmodel.dart';
import 'services/gyro_service.dart';
import 'services/hint_service.dart';
import 'services/processing/color_extractor_service.dart';
import 'services/processing/color_matching_service.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'presentation/navigation/landing_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await _createDependencies();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ColorRepository>.value(
          value: dependencies.colorRepository,
        ),
        ChangeNotifierProvider<GyroService>(
          create: (_) => GyroService(),
        ),
        Provider<ColorExtractorService>.value(
          value: dependencies.colorExtractorService,
        ),
        ChangeNotifierProvider<CameraViewModel>(
          create: (_) => CameraViewModel(
            dependencies.colorRepository,
            dependencies.colorExtractorService,
            dependencies.colorMatchingService,
            dependencies.hintService,
          ),
        ),
        ChangeNotifierProvider<ColorListViewModel>(
          create: (_) => ColorListViewModel(dependencies.colorRepository),
        ),
        ChangeNotifierProvider<HomePageViewModel>(
          create: (_) => HomePageViewModel(dependencies.colorRepository),
        ),
      ],
      child: const App(),
    ),
  );
}

Future<_AppDependencies> _createDependencies() async {
  final jsonDatabase = JsonDatabase('canonical_colors');
  final colorRepository = ColorRepository(jsonDatabase);
  await colorRepository.init();

  return _AppDependencies(
    colorRepository: colorRepository,
    colorExtractorService: ColorExtractorService(),
    colorMatchingService: ColorMatchingService(),
    hintService: HintService(),
  );
}

class _AppDependencies {
  const _AppDependencies({
    required this.colorRepository,
    required this.colorExtractorService,
    required this.colorMatchingService,
    required this.hintService,
  });

  final ColorRepository colorRepository;
  final ColorExtractorService colorExtractorService;
  final ColorMatchingService colorMatchingService;
  final HintService hintService;
}

class App extends StatelessWidget {
  // Creates the application shell.
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LandingPage(),
    );
  }
}