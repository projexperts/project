import 'package:flutter/material.dart';
import 'home_screen.dart';
import '../search/search_screen.dart';
import '../profile/profile_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int index = 0;

  final screens = const [
    HomeScreen(),
    SearchScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screens[index],
      ),

      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.black,
          border: Border(
            top: BorderSide(color: Colors.white24, width: 0.3),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.black,
          selectedItemColor: Colors.redAccent,
          unselectedItemColor: Colors.white70,
          currentIndex: index,
          showSelectedLabels: false,   // Removes text like Netflix
          showUnselectedLabels: false, // Clean minimal UI

          type: BottomNavigationBarType.fixed,

          onTap: (i) => setState(() => index = i),

          items: [
            _navItem(Icons.home, 0),
            _navItem(Icons.search, 1),
            _navItem(Icons.person, 2),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, int itemIndex) {
    final isSelected = index == itemIndex;

    return BottomNavigationBarItem(
      icon: AnimatedScale(
        scale: isSelected ? 1.25 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Icon(
          icon,
          color: isSelected ? Colors.redAccent : Colors.white70,
          size: 28,
        ),
      ),
      label: "",
    );
  }
}
