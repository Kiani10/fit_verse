import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/API/helper.dart';
import 'package:fit_verse/screens/bottom_navigation_bar/home/exercise_tab_bar/exercise_screen.dart';
import 'package:fit_verse/screens/dev/generate_planner_screen.dart';
import 'package:fit_verse/screens/dev/profile_screen.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:fit_verse/widgets/circular_percentage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String username = 'User';
  int completedExercises = 0;
  int totalExercises = 0;
  int percentage = 0;
  bool planExists = false;
  bool isLoading = true;
  List<dynamic> exercises = []; // << New List to store exercises
  Map<String, dynamic> data = {};

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
    _fetchFitnessPlan();
  }

  Future<void> _fetchUserProfile() async {
    final uid = await getFirebaseUid();
    if (uid == null) return;
    data['uid'] = uid.toString();
    final response = await ApiService.fetchUserProfile(uid);
    if (response.status == "success" && response.data != null) {
      final data = response.data;

      setState(() {
        username = "${data['first_name']} ${data['last_name']}";
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${response.message}")),
      );
    }
  }

  Future<void> _fetchFitnessPlan() async {
    final uid = await getFirebaseUid();
    if (uid == null) return;

    final today = DateTime.now();
    final dateStr =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    final response = await ApiService.fetchFitnessPlanDetails(
      firebaseUid: uid,
      date: dateStr,
    );

    if (response.status == "success" && response.data != null) {
      final fetchedExercises = response.data['exercises'] as List<dynamic>;
      setState(() {
        exercises = fetchedExercises;
        totalExercises = exercises.length;
        completedExercises = 0;
        percentage = 0;
        planExists = true;
        isLoading = false;
      });
    } else if (response.message.contains("No active fitness planner found")) {
      setState(() {
        planExists = false;
        isLoading = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${response.message}")),
      );
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    int count = exercises.length;
    int completedCount = 0;
    for (int i = 0; i < count; i++) {
      if (exercises[i]['logged'] == true) {
        completedCount++;
      }
    }

    double percentage = completedCount / count * 100;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0.15.sh,
          title: Padding(
            padding: EdgeInsets.only(left: 85.0.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good Morning! 👋',
                  style: GoogleFonts.poppins(
                    color: secondaryColor,
                    fontSize: const ResponsiveTextSize()
                        .getResponsiveTextSize(context, 12),
                  ),
                ),
                Text(
                  username,
                  style: TextStyle(
                    color: black,
                    fontWeight: FontWeight.bold,
                    fontSize: const ResponsiveTextSize()
                        .getResponsiveTextSize(context, 20),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            GestureDetector(
              onTap: () async {
                final uid = await getFirebaseUid();
                if (uid != null) {
                  Navigator.push(context, MaterialPageRoute(builder: (context) {
                    return UserProfileScreen(firebaseUid: uid);
                  }));
                }
              },
              child: Padding(
                padding: EdgeInsets.only(right: 120.0.w),
                child: CircleAvatar(
                  radius: 0.06.sw,
                  foregroundImage: const AssetImage('assets/images/man.png'),
                  backgroundColor: secondaryColor,
                ),
              ),
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  SizedBox(height: 10.h),

                  // Card Section
                  Center(
                    child: Container(
                      height: 0.18.sh,
                      width: 0.90.sw,
                      decoration: BoxDecoration(
                        color: planExists
                            ? const Color(0xffFF972A)
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: planExists
                                      ? 'Exercise Plan\n'
                                      : 'Create a Plan\n',
                                  style: GoogleFonts.poppins(
                                    color: white,
                                    fontSize: const ResponsiveTextSize()
                                        .getResponsiveTextSize(context, 20),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: planExists
                                      ? '${exercises.where((e) => e['logged'] == true).length}/${exercises.length} Completed'
                                      : '0/0 Completed',
                                  style: GoogleFonts.poppins(
                                    color: white,
                                    fontSize: const ResponsiveTextSize()
                                        .getResponsiveTextSize(context, 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CircularPercentage(
                            percentage: planExists ? percentage.toDouble() : 0,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Body Section
                  planExists
                      ? Expanded(
                          child: WorkoutTabsScreen(
                            data: data,
                            exercises: exercises, // Full exercises list at once
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: ElevatedButton(
                            onPressed: () {
                              // TODO: Navigate to create plan screen
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const FitnessPlannerScreen()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 30, vertical: 16),
                              textStyle: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            child: const Text("Create your fitness plan first"),
                          ),
                        ),
                ],
              ),
      ),
    );
  }
}
