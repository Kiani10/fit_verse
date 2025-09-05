import 'package:fit_verse/screens/onboarding/wieght_input_screen.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:fit_verse/utils/responsive_text.dart';
import 'package:fit_verse/widgets/animated_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AgeSelectionScreen extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String gender;

  const AgeSelectionScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.gender,
  });

  @override
  State<AgeSelectionScreen> createState() => _AgeSelectionScreenState();
}

class _AgeSelectionScreenState extends State<AgeSelectionScreen> {
  FixedExtentScrollController scrollController = FixedExtentScrollController();
  int selectedYear = DateTime.now().year - 18;

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;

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
                          text: '02',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: const ResponsiveTextSize()
                                .getResponsiveTextSize(context, 16),
                          ),
                        ),
                        TextSpan(
                          text: ' Age',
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
                  child: AnimatedSlider(currentIndex: 1),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "What's your birth year?",
                style: GoogleFonts.poppins(
                  fontSize: const ResponsiveTextSize()
                      .getResponsiveTextSize(context, 20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "It will help us to adjust the workout that best suits your age group",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: const ResponsiveTextSize()
                        .getResponsiveTextSize(context, 14),
                    color: secondaryColor,
                  ),
                ),
              ),
              SizedBox(height: 30.h),
              SizedBox(
                height: 250.h,
                child: ListWheelScrollView.useDelegate(
                  controller: scrollController,
                  itemExtent: 50,
                  perspective: 0.003,
                  onSelectedItemChanged: (index) {
                    setState(() {
                      selectedYear = currentYear - index;
                    });
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    builder: (context, index) {
                      final year = currentYear - index;
                      return Center(
                        child: Text(
                          '$year',
                          style: GoogleFonts.poppins(
                            fontSize: 140.sp,
                            fontWeight: year == selectedYear
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: year == selectedYear
                                ? Colors.blue
                                : Colors.grey,
                          ),
                        ),
                      );
                    },
                    childCount: 100,
                  ),
                ),
              ),
              SizedBox(height: 40.h),
              GestureDetector(
                onTap: () {
                  final age = DateTime.now().year - selectedYear;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WeightInputScreen(
                        firstName: widget.firstName,
                        lastName: widget.lastName,
                        gender: widget.gender,
                        age: age,
                      ),
                    ),
                  );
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
    );
  }
}
