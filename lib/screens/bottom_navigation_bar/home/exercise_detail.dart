import 'package:fit_verse/global.dart';
import 'package:fit_verse/screens/bottom_navigation_bar/home/exercise_session_screen.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // kExerciseMeta

class ExerciseDetailScreen extends StatelessWidget {
  final String exerciseName;
  final int reps;
  final Map<String, dynamic> exerciseMeta;
  const ExerciseDetailScreen(
      {super.key,
      required this.exerciseName,
      required this.reps,
      required this.exerciseMeta});

  @override
  Widget build(BuildContext context) {
    final data = kExerciseMeta[exerciseName]!;
    print("detail");
    print(exerciseMeta);
    print("detail");
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          /// ---------- Header image ----------
          SizedBox(
            height: 0.35.sh,
            width: double.infinity,
            child: Image.asset(
              data['imagePath'],
              fit: BoxFit.cover,
            ),
          ),

          /// ---------- Back button ----------
          SafeArea(
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          /// ---------- Name on image ----------
          Positioned(
            left: 20,
            bottom: 20,
            child: Text(
              exerciseName,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          /// ---------- Draggable / scrollable sheet ----------
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.65,
            maxChildSize: 0.9,
            builder: (_, controller) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                controller: controller,
                children: [
                  /// Reps / duration
                  Text(
                    '$reps ${reps == 1 ? 'x rep' : 'x reps'}',
                    style: GoogleFonts.poppins(
                      color: primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  /// Instructions
                  _sectionTitle('Instructions:'),
                  ..._bulletList(data['instructions']),

                  const SizedBox(height: 24),

                  /// Common mistakes
                  _sectionTitle('Common mistakes:'),
                  ..._bulletList(data['commonMistakes']),
                  const SizedBox(height: 80), // spacing above Start button
                ],
              ),
            ),
          ),

          /// ---------- Start button ----------
          Positioned(
            bottom: 20,
            left: 24,
            right: 24,
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExerciseSessionScreen(
                          data: exerciseMeta,
                          exerciseName: exerciseName,
                          reps: reps),
                    ),
                  );
                },
                child: Text(
                  'Start',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ---------- Helpers ----------
  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  List<Widget> _bulletList(List<dynamic> lines) => lines
      .map(
        (l) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(fontSize: 16)),
              Expanded(
                child: Text(
                  l,
                  style: GoogleFonts.figtree(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      )
      .toList();
}
