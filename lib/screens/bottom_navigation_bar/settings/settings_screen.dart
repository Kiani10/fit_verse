// ignore_for_file: use_build_context_synchronously

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fit_verse/screens/dev/generate_planner_Screen.dart';
import 'package:fit_verse/screens/dev/pictuer_upload_screen.dart';
import 'package:fit_verse/screens/dev/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:fit_verse/screens/authentication/login_screen.dart';
import 'package:fit_verse/utils/colors.dart';

import '../../../API/helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
          ),
        ],
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              'Account',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // Profile
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final uid = await getFirebaseUid();
              if (uid != null) {
                print("Stored Firebase UID: $uid");
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => UserProfileScreen(firebaseUid: uid!)),
              );
            },
          ),

          // Generate Plan
          ListTile(
            leading: const Icon(Icons.fitness_center_outlined),
            title: const Text('Generate Fitness Plan'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FitnessPlannerScreen()),
              );
            },
          ),
           ListTile(
            leading: const Icon(Icons.fitness_center_outlined),
            title: const Text('Upload pics for face detection during exercise'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final String ? uid = await getFirebaseUid();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PictureUploadScreen(firebaseUid: uid,images: const [],)),
              );
            },
          ),

          // Optional: Theme / About
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              'App Preferences',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.color_lens_outlined),
            title: const Text('Theme'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Implement theme switching
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Theme settings coming soon!")),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'FitVerse',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 FitVerse Inc.',
              );
            },
          ),
        ],
      ),
    );
  }
}
