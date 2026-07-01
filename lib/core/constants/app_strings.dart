class AppStrings {
  AppStrings._();

  static const String appName = 'Color Hunter';

  static const String cameraTitle = 'Camera';
  static const String homeTitle = 'Menu';
  static const String listTitle = 'List';

  static const String cameraHelpText =
      'Use this page to snap photos of interesting objects. The game will '
      'extract the dominant colors and try to unlock them for you!';
  static const String homeHelpText =
      'This is your central hub. View your overall progress and discover '
      'your next color hunting goals.';
  static const String listHelpText =
      'Browse through all your discovered colors. Tap on an unlocked color '
      'to see the photograph that originally discovered it.';

  static const String dominantColorsLabel = 'Dominant Colors';
  static const String hintButtonLabel = 'Hint';
  static const String snapButtonLabel = 'Snap a Photo!';
  static const String retryButtonLabel = 'Retry';
  static const String gotItButtonLabel = 'Got it';
  static const String awesomeButtonLabel = 'Awesome!';
  static const String pageInfoTitle = 'Page Information';
  static const String colorUnlockedTitle = 'Color Unlocked!';
  static const String singleUnlockMessage =
      'You successfully found and unlocked a new color!';
  static const String multipleUnlockMessagePrefix =
      'Wow! You found and unlocked ';
  static const String multipleUnlockMessageSuffix = ' new colors!';

  static const String loadingCameraLabel = 'Initializing camera...';
  static const String simulationModeTitle = 'Simulation Mode Active';
  static const String simulationModeDescription =
      'No camera hardware detected.\n'
      'Capturing will simulate finding a random color.';
  static const String allColorsUnlockedHint =
      "You've unlocked all colors! Outstanding!";
  static const String hintPrefix = 'Hint: ';
  static const String cameraInitializationErrorPrefix =
      'Failed to initialize camera: ';
  static const String cameraCaptureErrorPrefix = 'Error during photo capture: ';
  static const String noColorsLabel = 'No colors available';
  static const String notDiscoveredLabel = 'Not Discovered';
  static const String hiddenHexLabel = '#??????';
  static const String progressSuffix = 'complete';
}
