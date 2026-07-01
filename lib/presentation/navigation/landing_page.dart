import 'package:flutter/material.dart';

import '../camera/camera_page.dart';
import '../list/color_list_page.dart';
import '../menu/home_page_content.dart';
import '../../core/widgets/app_bottom_navigation.dart';

// Root navigation shell for the app.
class LandingPage extends StatefulWidget {
  // Creates a [LandingPage] widget.
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  int _selectedIndex = 1;

  final List<Widget> _pages = [
    const CameraPage(),
    const HomePageContent(),
    const ColorListPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_selectedIndex],
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
