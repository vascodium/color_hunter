import 'package:flutter/material.dart';

import '../constants/app_strings.dart';

// Bottom navigation bar for the app's primary sections.
class AppBottomNavigation extends StatelessWidget {
  // The zero-based index of the currently active destination.
  final int selectedIndex;

  // Called when the user taps a navigation destination.
  final ValueChanged<int> onDestinationSelected;

  // Creates an [AppBottomNavigation] widget.
  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 80,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.image_outlined),
          label: AppStrings.cameraTitle,
        ),
        NavigationDestination(
          icon: Icon(Icons.folder_outlined),
          selectedIcon: Icon(Icons.folder),
          label: AppStrings.homeTitle,
        ),
        NavigationDestination(
          icon: Icon(Icons.menu),
          label: AppStrings.listTitle,
        ),
      ],
    );
  }
}
