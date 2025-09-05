import 'package:fit_verse/screens/onboarding/get_started_screen.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:fit_verse/widgets/animated_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class WeightInputScreen extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String gender;
  final int age;

  const WeightInputScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.age,
  });

  @override
  State<WeightInputScreen> createState() => _WeightInputScreenState();
}

class _WeightInputScreenState extends State<WeightInputScreen> {
  final TextEditingController _weightController = TextEditingController();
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
                          text: '03',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: const ResponsiveTextSize()
                                .getResponsiveTextSize(context, 16),
                          ),
                        ),
                        TextSpan(
                          text: ' Weight',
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
                  child: AnimatedSlider(currentIndex: 2),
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
                  "What's your weight (kg)?",
                  style: GoogleFonts.poppins(
                    fontSize: const ResponsiveTextSize()
                        .getResponsiveTextSize(context, 20),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  "We'll use this to personalize your plan",
                  textAlign: TextAlign.center,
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
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Weight (kg)",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your weight';
                      }
                      final doubleVal = double.tryParse(value);
                      if (doubleVal == null || doubleVal <= 0) {
                        return 'Enter a valid number';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(height: 40.h),
                GestureDetector(
                  onTap: () {
                    if (_formKey.currentState!.validate()) {
                      final double weight =
                          double.parse(_weightController.text);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => GetStartedScreen(
                            firstName: widget.firstName,
                            lastName: widget.lastName,
                            gender: widget.gender,
                            age: widget.age,
                            weight: weight,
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
