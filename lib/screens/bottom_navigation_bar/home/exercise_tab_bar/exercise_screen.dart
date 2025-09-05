import 'package:fit_verse/screens/bottom_navigation_bar/home/exercise_detail.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class WorkoutTabsScreen extends StatefulWidget {
  final List<dynamic> exercises;
  final Map<String, dynamic> data;

  // final String exerciseName;
  const WorkoutTabsScreen(
      {super.key, required this.exercises, required this.data});

  @override
  State<WorkoutTabsScreen> createState() => _WorkoutTabsScreenState();
}

class _WorkoutTabsScreenState extends State<WorkoutTabsScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, right: 16.0, left: 16.0),
      child: ListView.builder(
        itemCount: widget.exercises.length,
        itemBuilder: (context, index) {
          final exercise = widget.exercises[index];
          final title = exercise['name'];
          final reps = exercise['reps_or_duration'];
          final isLogged = exercise['logged'];
          final imgName = "assets/exercise_images/" + title + ".png";
          final dataToSend = Map<String, dynamic>.from(widget.data)
            ..["exercise_id"] = exercise['exercise_id'];

          // print(dataToSend);
          return exerciseCard(isLogged, title, reps, imgName, dataToSend);
          //assets/images/shoulder_back.jpg
        },
      ),
    );
  }

  Widget exerciseCard(
    bool isLogged,
    String title,
    int reps,
    String imagePath,
    Map<String, dynamic> data,
  ) {
    return Stack(
      children: [
        // ▶ main card
        GestureDetector(
          onTap: isLogged
              ? null
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExerciseDetailScreen(
                        exerciseMeta: data,
                        exerciseName: title,
                        reps: reps,
                      ),
                    ),
                  ),
          child: Container(
            height: 0.25.sh,
            width: 0.92.sw,
            padding: EdgeInsets.only(left: 0.05.sw),
            margin: EdgeInsets.only(bottom: 0.02.sh),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              // green outline only when logged
              border: isLogged
                  ? Border.all(color: Colors.greenAccent, width: 3)
                  : null,
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.cover,
                opacity: 0.8,
              ),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '$title\n',
                      style: GoogleFonts.poppins(
                        color: white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextSpan(
                      text: '$reps  reps/duration',
                      style: GoogleFonts.figtree(
                        color: white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ✔ tick badge (only when logged)
        if (isLogged)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.greenAccent,
              ),
              child: const Icon(Icons.check, size: 18, color: Colors.white),
            ),
          ),
      ],
    );
  }
}
