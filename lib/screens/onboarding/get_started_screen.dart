import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/API/helper.dart';
import 'package:fit_verse/screens/bottom_navigation_bar/bottom_navigation_bar_screen.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/custom_button.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class GetStartedScreen extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String gender;
  final int age;
  final double weight;

  const GetStartedScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.age,
    required this.weight,
  });

  @override
  State<GetStartedScreen> createState() => _GetStartedScreenState();
}

class _GetStartedScreenState extends State<GetStartedScreen> {
  bool isLoading = false;

  void _submitProfile() async {
    setState(() => isLoading = true);

    final firebaseUid = await getFirebaseUid();
    final response = await ApiService.upsertUserProfile({
      "firebase_uid": firebaseUid,
      "first_name": widget.firstName,
      "last_name": widget.lastName,
      "gender": widget.gender,
      "age": widget.age,
      "weight": widget.weight,
    });

    setState(() => isLoading = false);

    if (response.status == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile created successfully!")),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (context) => const BottomNavigationBarScreen()),
        (Route<dynamic> route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Failed to create profile: ${response.message}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: white,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                white,
                primaryColor.withOpacity(0.2),
              ],
              begin: Alignment.center,
              end: Alignment.bottomCenter,
              stops: const [0.6, 1],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Image.asset(
                  'assets/images/trainer_pic_and_holder.png',
                  height: 0.4.sh,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Hello!',
                style: GoogleFonts.poppins(
                  fontSize: const ResponsiveTextSize()
                      .getResponsiveTextSize(context, 36),
                  fontWeight: FontWeight.w600,
                  color: black,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'I’m your Personal trainer.\nHere are some questions to tailor\n your personalized plan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: const ResponsiveTextSize()
                      .getResponsiveTextSize(context, 14),
                  fontWeight: FontWeight.w400,
                  color: black,
                ),
              ),
              SizedBox(height: 50.h),
              SizedBox(
                width: 0.4.sw,
                height: 0.05.sh,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomButton(
                        buttonText: 'I’m ready',
                        onPressed: _submitProfile,
                      ),
              ),
              SizedBox(height: 100.h),
            ],
          ),
        ),
      ),
    );
  }
}
