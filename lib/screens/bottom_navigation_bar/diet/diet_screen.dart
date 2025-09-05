import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/API/helper.dart';
import 'package:fit_verse/global.dart';
import 'package:fit_verse/models/dietmeal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:fit_verse/widgets/circular_percentage.dart';

import '../../dev/profile_screen.dart';

class DietScreen extends StatefulWidget {
  const DietScreen({super.key});

  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  String? firebaseUid;
  String username = 'User';
  int doneCount = 0;
  int plannerId = 0;
  int dayNumber = 0;
  List<DietMeal> meals = [];
  bool isLoading = true;
  bool isError = false;
  Map<String, dynamic> data = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadDietData();
    _fetchUserProfile();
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

  Future<void> _loadDietData() async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    try {
      firebaseUid = await getFirebaseUid();

      final today = DateTime.now();
      final dateStr =
          "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

      final response = await ApiService.fetchFitnessPlanDetails(
        firebaseUid: firebaseUid!,
        date: dateStr,
      );

      if (response.status == "success") {
        final data = response.data;
        plannerId = data['planner_id'];
        dayNumber = data['day_number'];

        final fetchedMeals =
            (data['diet'] as List).map((e) => DietMeal.fromJson(e)).toList();

        setState(() {
          meals = fetchedMeals;
          doneCount = meals.where((m) => m.status).length;
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load diet data.");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        isError = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  Future<void> _markMealAsDone(String mealType) async {
    try {
      await ApiService.updateMealStatus(
        plannerId: plannerId,
        dayNumber: dayNumber,
        mealType: mealType,
        value: true,
      );
      _loadDietData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating meal: ${e.toString()}")),
      );
    }
  }

  Widget buildMealTab(String type) {
    final meal = meals.firstWhere(
      (m) => m.mealType == type,
      orElse: () => DietMeal(mealType: '', description: '', status: false),
    );

    return buildMealCard(meal);
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            : isError
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Failed to load data!"),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loadDietData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                          ),
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      SizedBox(height: 10.h),
                      Container(
                        height: 0.18.sh,
                        width: 0.90.sw,
                        decoration: BoxDecoration(
                          color: const Color(0xffFF972A),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'My Diet Plan\n',
                                      style: GoogleFonts.poppins(
                                        color: white,
                                        fontSize: const ResponsiveTextSize()
                                            .getResponsiveTextSize(context, 20),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'For Today\n',
                                      style: GoogleFonts.poppins(
                                        color: white,
                                        fontSize: const ResponsiveTextSize()
                                            .getResponsiveTextSize(context, 20),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              CircularPercentage(
                                percentage:
                                    ((doneCount / 3) * 100).round().toDouble(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TabBar(
                        controller: _tabController,
                        indicatorColor: Colors.transparent,
                        labelColor: black,
                        unselectedLabelColor: secondaryColor,
                        labelStyle:
                            GoogleFonts.poppins(fontWeight: FontWeight.bold),
                        dividerColor: Colors.transparent,
                        tabs: const [
                          Tab(text: "Breakfast"),
                          Tab(text: "Lunch"),
                          Tab(text: "Dinner"),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            buildMealTab("breakfast"),
                            buildMealTab("lunch"),
                            buildMealTab("dinner"),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget buildMealCard(DietMeal meal) {
    final details = dietDetails[meal.description] ?? {};
    final nutrients = details["nutrients"] ?? {};
    final ingredients = details["ingredients"] ?? [];
    final imagePath = details["image"] ?? "assets/images/default.jpg";
    final calories = details["calories"] ?? "N/A";
    return SingleChildScrollView(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meal.description,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Calories: $calories",
                          style: const TextStyle(color: Colors.orange)),
                      const SizedBox(height: 6),
                      const Text("Nutrients:",
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: nutrients.entries.map<Widget>((entry) {
                            return Text(
                              "• ${entry.key}: ${entry.value}",
                              style: const TextStyle(color: Colors.orange),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text("Ingredients:",
                          style: TextStyle(color: Colors.white, fontSize: 14)),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: ingredients.map<Widget>((item) {
                            return Text(
                              item,
                              style: const TextStyle(color: Colors.orange),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    imagePath,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!meal.status)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _markMealAsDone(meal.mealType),
                    icon: const Icon(Icons.check),
                    label: const Text("Mark Done"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 16),
                    ),
                  ),
                ],
              )
            else
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green, width: 1.5),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 28),
                      SizedBox(width: 10),
                      Text(
                        "Completed",
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
