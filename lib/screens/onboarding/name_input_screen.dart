import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fit_verse/screens/onboarding/gender_selection.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:fit_verse/widgets/animated_slider.dart';

class NameInputScreen extends StatefulWidget {
  const NameInputScreen({super.key});

  @override
  State<NameInputScreen> createState() => _NameInputScreenState();
}

class _NameInputScreenState extends State<NameInputScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: white,
          toolbarHeight: 0.1.sh,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          title: SizedBox(
            height: 0.05.sh,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 80,
                  right: 0,
                  bottom: 0,
                  top: 0.5,
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '01',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: const ResponsiveTextSize()
                                .getResponsiveTextSize(context, 16),
                          ),
                        ),
                        TextSpan(
                          text: ' Name',
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: const ResponsiveTextSize()
                                .getResponsiveTextSize(context, 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Positioned(
                  bottom: 0,
                  left: -60,
                  right: 0,
                  child: AnimatedSlider(currentIndex: 0),
                ),
              ],
            ),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [white, primaryColor.withOpacity(0.2)],
              begin: Alignment.center,
              end: Alignment.bottomCenter,
              stops: const [0.5, 1],
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "What's your name?",
                  style: GoogleFonts.poppins(
                    fontSize: const ResponsiveTextSize()
                        .getResponsiveTextSize(context, 20),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  "Let’s get to know you",
                  style: GoogleFonts.poppins(
                    fontSize: const ResponsiveTextSize()
                        .getResponsiveTextSize(context, 14),
                    color: secondaryColor,
                  ),
                ),
                SizedBox(height: 40.h),
                Padding(
                  padding: const EdgeInsets.only(right: 16, left: 16),
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: InputDecoration(
                      labelText: "First Name",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your first name';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 20.h),
                Padding(
                  padding: const EdgeInsets.only(right: 16, left: 16),
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: InputDecoration(
                      labelText: "Last Name",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your last name';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 40.h),
                GestureDetector(
                  onTap: () {
                    if (_formKey.currentState!.validate()) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GenderSelectionScreen(
                            firstName: _firstNameController.text.trim(),
                            lastName: _lastNameController.text.trim(),
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: 0.9.sw,
                    height: 0.07.sh,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Next',
                      style: GoogleFonts.poppins(
                        fontSize: const ResponsiveTextSize()
                            .getResponsiveTextSize(context, 16),
                        color: white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
