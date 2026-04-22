import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String selectedProfile = "Nikhil";

  final List<String> profiles = [
    "Nikhil",
    "Guest",
    "Kids",
  ];

  final List<Color> avatarColors = [
    Colors.redAccent,
    Colors.blueAccent,
    Colors.greenAccent,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Who's Watching?",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),

      body: Center(
        child: Wrap(
          spacing: 30,
          runSpacing: 30,
          alignment: WrapAlignment.center,
          children: List.generate(profiles.length, (index) {
            return _profileTile(
              profiles[index],
              avatarColors[index % avatarColors.length],
            );
          }),
        ),
      ),
    );
  }

  // ------------------------------------------
  // Profile Avatar Widget
  // ------------------------------------------
  Widget _profileTile(String name, Color color) {
    bool isSelected = (name == selectedProfile);

    return GestureDetector(
      onTap: () {
        setState(() => selectedProfile = name);

        // Later: Switch profile logic, load user categories, preferences, etc.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$name profile selected")),
        );
      },
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
            ),
            child: CircleAvatar(
              radius: 45,
              backgroundColor: color,
              child: Text(
                name[0].toUpperCase(),
                style: const TextStyle(
                    fontSize: 36, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            name,
            style: TextStyle(
              color: Colors.white,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
