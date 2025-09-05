// import 'dart:async';
// import 'dart:convert';
// // ignore: deprecated_member_use
// //import 'dart:ui' as ui;
// import 'dart:ui_web' as ui_web; // Use dart:ui_web for web platform views
// import 'dart:html' as html;
// import 'package:fit_verse/API/api_handler.dart';
// import 'package:fit_verse/API/helper.dart';
// import 'package:fit_verse/global.dart';
// import 'package:fit_verse/utils/colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:http/http.dart' as http;

// class ExerciseSessionScreen extends StatefulWidget {
//   final String exerciseName;
//   final int reps;
//   final Map<String, dynamic> data;

//   const ExerciseSessionScreen({
//     super.key,
//     required this.exerciseName,
//     required this.reps,
//     required this.data,
//   });

//   @override
//   State<ExerciseSessionScreen> createState() => _ExerciseSessionScreenState();
// }

// class _ExerciseSessionScreenState extends State<ExerciseSessionScreen> {
//   late final Map<String, dynamic> _meta;
//   Timer? _ticker;
//   int _seconds = 0;
//   bool _inSession = false;
//   int _totalReps = 0;
//   int _correctReps = 0;
//   int _incorrectReps = 0;

//   // Video Stream
//   // final String baseUrl =
//   //     'http://192.168.100.192:5000/exercise'; // Replace with your actual IP
//   final String baseUrl =ApiService.baseUrl;
//   bool isStreaming = false;
//   late String viewType;

//   @override
//   void initState() {
//     super.initState();
//     _meta = kExerciseMeta[widget.exerciseName]!;
//     viewType = 'video-view-${DateTime.now().millisecondsSinceEpoch}';
//   }

//   @override
//   void dispose() {
//     _ticker?.cancel();
//     _stopStream(); // Ensure stream is stopped
//     super.dispose();
//   }

//   /* ---------------- session controls ---------------- */
//   void _start() {
//     setState(() => _inSession = true);
//     _startStream();
//     _ticker = Timer.periodic(
//       const Duration(seconds: 1),
//       (_) => setState(() => _seconds++),
//     );
//   }

//   void _stopAndPromptLog() async {
//     _ticker?.cancel();
//     await _stopStream();
//     _showLogDialog();
//   }

//   /* ---------------- MJPEG STREAM ---------------- */
//   Future<void> _registerView() async {
//     if (widget.exerciseName == "Pushups") {
//       _setMode('/set-mode/pushup');
//     } else if (widget.exerciseName == "Squats") {
//       _setMode('/set-mode/squat');
//     } else {
//       // Show a message prompt if exercise is not supported
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('No model available for "${widget.exerciseName}".'),
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return; // Exit early since no valid model
//     }

//     // ignore: undefined_prefixed_name
//     ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
//       final img = html.ImageElement()
//         ..src = '$baseUrl/exercise/start-stream'
//         ..style.width = '100%'
//         ..style.height = '100%'
//         ..style.objectFit = 'cover';
//       return img;
//     });
//   }

//   Future<void> _startStream() async {
//     _registerView();
//     setState(() => isStreaming = true);
//   }

//   Future<void> _setMode(String mode) async {
//     final url = Uri.parse('$baseUrl/exercise/set_session_uid');
//     final uid = await getFirebaseUid();
//   try {
//     final response = await http.post(
//       url,
//       headers: {
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({
//         'firebaseUid': uid,
//       }),
//     );

//     if (response.statusCode == 200) {
//       debugPrint("Session UID set successfully: ${response.body}");
//     } else {
//       debugPrint("Failed to set session UID. Status: ${response.statusCode}, Body: ${response.body}");
//     }
//   } catch (e) {
//     debugPrint("Error occurred while setting session UID: $e");
//   }
//     try {
//       await http.get(Uri.parse('$baseUrl/exercise/$mode'));
//     } catch (e) {
//       debugPrint("Failed to change mode: $e");
//     }
//     // ignore: undefined_prefixed_name
//     ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
//       final img = html.ImageElement()
//         ..src = '$baseUrl/exercise/start-stream'
//         ..style.width = '100%'
//         ..style.height = '100%'
//         ..style.objectFit = 'cover';
//       return img;
//     });
//     //setState(() => isStreaming = false);
//   }

//   Future<void> _stopStream() async {
//     try {
//       final response = await http.get(Uri.parse('$baseUrl/exercise/stop-stream'));
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           isStreaming = false;
//           if (data['squat_counts'] != null) {
//             _totalReps = data['squat_counts']['total'] ?? 0;
//             _correctReps = data['squat_counts']['correct'] ?? 0;
//             _incorrectReps = data['squat_counts']['incorrect'] ?? 0;
//           } else if (data['pushup_counts'] != null) {
//             _totalReps = data['pushup_counts']['total'] ?? 0;
//             _correctReps = data['pushup_counts']['correct'] ?? 0;
//             _incorrectReps = data['pushup_counts']['incorrect'] ?? 0;
//           }
//         });
//       } else {
//         debugPrint("Failed to stop stream: ${response.statusCode}");
//       }
//     } catch (e) {
//       debugPrint("Failed to stop stream: $e");
//     }
//   }

//   /* ---------------- dialog & API ---------------- */
//   void _showLogDialog() {
//     bool completedAll = true;
//     final TextEditingController repsCtl =
//         TextEditingController(text: widget.reps.toString());

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) => StatefulBuilder(
//         builder: (ctx, setState) => AlertDialog(
//           title: const Text("Log Exercise"),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               CheckboxListTile(
//                 dense: true,
//                 contentPadding: EdgeInsets.zero,
//                 title: Text("I completed all ${widget.reps} reps"),
//                 value: completedAll,
//                 onChanged: (v) => setState(() => completedAll = v ?? true),
//               ),
//               if (!completedAll)
//                 TextField(
//                   controller: repsCtl,
//                   keyboardType: TextInputType.number,
//                   decoration: const InputDecoration(
//                     labelText: "Reps completed",
//                   ),
//                 ),
//               const SizedBox(height: 8),
//               Text(
//                 "Duration: ${_formatTime(_seconds)}",
//                 style: const TextStyle(fontSize: 14),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               child: const Text("Cancel"),
//               onPressed: () => Navigator.pop(ctx),
//             ),
//             ElevatedButton(
//               child: const Text("Create Log"),
//               onPressed: () async {
//                 final repsDone = completedAll
//                     ? widget.reps
//                     : int.tryParse(repsCtl.text) ?? -1;
//                 if (!_validateReps(repsDone, completedAll)) return;
//                 Navigator.pop(ctx);
//                 await _submitLog(repsDone);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   bool _validateReps(int repsDone, bool completedAll) {
//     if (repsDone < 0 || repsDone > widget.reps) {
//       _showSnack("Reps must be between 0 and ${widget.reps}");
//       return false;
//     }
//     if (!completedAll && repsDone == widget.reps) {
//       _showSnack("Uncheck 'completed all' or adjust reps");
//       return false;
//     }
//     return true;
//   }

// //here we have to send done,correct,and incorrect reps
//   Future<void> _submitLog(int repsDone) async {
//     final res = await ApiService.logExercise(
//       firebaseUid: widget.data["uid"],
//       exerciseId: widget.data["exercise_id"],
//       actualReps: repsDone,
//       actualDurationSec: _seconds,
//       totalReps: _totalReps,
//       correctReps: _correctReps,
//       incorrectReps: _incorrectReps,
//     );

//     _showSnack(res.message, isError: res.status != "success", durationSec: 3);

//     if (mounted) Navigator.pop(context);
//   }

//   void _showSnack(String msg, {bool isError = false, int durationSec = 2}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isError ? Colors.red : Colors.green,
//         duration: Duration(seconds: durationSec),
//       ),
//     );
//   }

//   /* ---------------- UI ---------------- */
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Column(
//         children: [
//           _buildHeader(),
//           Expanded(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 110.w, vertical: 24.h),
//               child: Column(
//                 children: [
//                   _inSession ? _livePanel() : _readyPanel(),
//                   const Spacer(),
//                   _buildBottomButton(),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader() => Stack(
//         children: [
//           ClipRRect(
//             borderRadius: const BorderRadius.vertical(bottom: Radius.zero),
//             child: SizedBox(
//               height: 0.35.sh,
//               width: double.infinity,
//               child: Image.asset(_meta['imagePath'], fit: BoxFit.cover),
//             ),
//           ),
//           SafeArea(
//             child: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//           ),
//           Positioned(
//             left: 24,
//             bottom: 16,
//             child: Text(
//               '${widget.exerciseName} (x ${widget.reps})',
//               style: GoogleFonts.poppins(
//                 color: Colors.white,
//                 fontSize: 32,
//                 fontWeight: FontWeight.w700,
//                 shadows: const [
//                   Shadow(
//                     offset: Offset(0, 2),
//                     blurRadius: 6,
//                     color: Colors.black45,
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ],
//       );

//   Widget _buildBottomButton() => SizedBox(
//         width: double.infinity,
//         height: 56,
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: primaryColor,
//             shape:
//                 RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           ),
//           onPressed: _inSession ? _stopAndPromptLog : _start,
//           child: Text(
//             _inSession ? 'Done' : 'Start',
//             style: GoogleFonts.poppins(
//               fontSize: 18,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//         ),
//       );

//   Widget _readyPanel() => Column(
//         children: [
//           SizedBox(height: 120.h),
//           Text('Are you',
//               style: GoogleFonts.poppins(
//                   fontSize: 200.sp,
//                   color: Colors.blue[800],
//                   fontWeight: FontWeight.w600)),
//           Text('READY?',
//               style: GoogleFonts.poppins(
//                   fontSize: 400.sp,
//                   color: Colors.blue[800],
//                   fontWeight: FontWeight.w800)),
//         ],
//       );

//   Widget _livePanel() => Padding(
//         padding: EdgeInsets.symmetric(vertical: 16.h),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Live Video Panel
//             Container(
//               width: 0.8.sw,
//               padding: EdgeInsets.all(16.w),
//               margin: EdgeInsets.only(bottom: 24.h),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade300,
//                 borderRadius: BorderRadius.circular(14.r),
//               ),
//               child: Stack(
//                 children: [
//                   const Positioned(
//                     top: 8,
//                     left: 8,
//                     child: Text(
//                       'Posture Detection',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                   // Video Feed or Placeholder Icon
//                   Center(
//                     child: AspectRatio(
//                       aspectRatio: 4 / 3, // or 4/3 depending on your stream
//                       child: Container(
//                         alignment: Alignment.center,
//                         child: isStreaming
//                             ? HtmlElementView(viewType: viewType)
//                             : Icon(
//                                 Icons.smart_display,
//                                 size: 80.sp,
//                                 color: Colors.black87,
//                               ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // Timer Text
//             FittedBox(
//               fit: BoxFit.scaleDown,
//               child: Text(
//                 _formatTime(_seconds),
//                 style: GoogleFonts.poppins(
//                   fontSize: 300.sp.clamp(24.sp, 60.sp),
//                   fontWeight: FontWeight.w700,
//                   color: Colors.blue.shade800,
//                   letterSpacing: 2,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );

//   String _formatTime(int s) =>
//       '${(s ~/ 60).toString().padLeft(1, '0')}:${(s % 60).toString().padLeft(2,'0')}';
// }
import 'dart:async';
import 'dart:convert';
import 'dart:ui_web' as ui_web;
import 'dart:html' as html;
import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/API/helper.dart';
import 'package:fit_verse/global.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class ExerciseSessionScreen extends StatefulWidget {
  final String exerciseName;
  final int reps;
  final Map<String, dynamic> data;

  const ExerciseSessionScreen({
    super.key,
    required this.exerciseName,
    required this.reps,
    required this.data,
  });

  @override
  State<ExerciseSessionScreen> createState() => _ExerciseSessionScreenState();
}

class _ExerciseSessionScreenState extends State<ExerciseSessionScreen> {
  late final Map<String, dynamic> _meta;
  Timer? _ticker;
  int _seconds = 0;
  bool _inSession = false;
  int _totalReps = 0;
  int _correctReps = 0;
  int _incorrectReps = 0;

  final String baseUrl = ApiService.baseUrl;
  bool isStreaming = false;
  // This unique key will force a rebuild/re-registration of the HtmlElementView
  // when the stream starts/stops.
  Key _htmlViewKey = UniqueKey();


  @override
  void initState() {
    super.initState();
    _meta = kExerciseMeta[widget.exerciseName]!;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _stopStream(); // Ensure stream is stopped
    super.dispose();
  }

  /* ---------------- session controls ---------------- */
  void _start() async {
    // Reset state for a new session
    _seconds = 0;
    _totalReps = 0;
    _correctReps = 0;
    _incorrectReps = 0;

    // 1. Set mode and session UID
    String modePath;
    if (widget.exerciseName == "Pushups") {
      modePath = '/set-mode/pushup';
    } else if (widget.exerciseName == "Squats") {
      modePath = '/set-mode/squat';
    } else {
      if (mounted) { // Check mounted before showing snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No model available for this exercise.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      return; // Exit early since no valid model
    }

    // Set UID first
    final uid = await getFirebaseUid();
    if (uid != null) {
      final urlUid = Uri.parse('$baseUrl/exercise/set_session_uid');
      try {
        final response = await http.post(
          urlUid,
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'firebaseUid': uid,
          }),
        );
        if (response.statusCode == 200) {
          debugPrint("Session UID set successfully: ${response.body}");
        } else {
          debugPrint("Failed to set session UID. Status: ${response.statusCode}, Body: ${response.body}");
        }
      } catch (e) {
        debugPrint("Error occurred while setting session UID: $e");
      }
    } else {
      debugPrint("Firebase UID is null, cannot set session UID.");
      // You might want to prevent starting the session or show a warning here
    }

    // Then set mode
    try {
      await http.get(Uri.parse('$baseUrl/exercise$modePath'));
      debugPrint("Exercise mode set to: ${widget.exerciseName}");
    } catch (e) {
      debugPrint("Failed to change mode: $e");
      if (mounted) { // Check mounted before showing snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to set exercise mode. Please try again.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
      return; // Prevent stream from starting if mode failed
    }

    // 2. Register the view factory with the stream URL
    // We register the factory right before we're about to render the HtmlElementView
    // This is more reliable than trying to modify an already existing element.
    final String currentViewType = 'video-view-${DateTime.now().millisecondsSinceEpoch}';
    ui_web.platformViewRegistry.registerViewFactory(currentViewType, (int viewId) {
      final img = html.ImageElement()
        ..src = '$baseUrl/exercise/start-stream' // Set the src here directly
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'cover';
      debugPrint('Registered new HtmlElementView factory for: $currentViewType with src: ${img.src}');
      return img;
    });


    // 3. Update state to start streaming and show the video panel
    if (mounted) { // Check mounted before setState
      setState(() {
        _inSession = true;
        isStreaming = true; // Set to true to trigger rendering of HtmlElementView
        _htmlViewKey = ValueKey(currentViewType); // Assign new key to force rebuild
      });
    }


    // 4. Start the timer
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (mounted) { // Check mounted for timer callback
          setState(() => _seconds++);
        }
      },
    );
  }

  void _stopAndPromptLog() async {
    _ticker?.cancel();
    await _stopStream();
    _showLogDialog();
  }

  /* ---------------- MJPEG STREAM ---------------- */

  Future<void> _stopStream() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/exercise/stop-stream'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) { // Check mounted before setState
          setState(() {
            isStreaming = false; // Set streaming to false to hide the view
            if (data['squat_counts'] != null) {
              _totalReps = data['squat_counts']['total'] ?? 0;
              _correctReps = data['squat_counts']['correct'] ?? 0;
              _incorrectReps = data['squat_counts']['incorrect'] ?? 0;
            } else if (data['pushup_counts'] != null) {
              _totalReps = data['pushup_counts']['total'] ?? 0;
              _correctReps = data['pushup_counts']['correct'] ?? 0;
              _incorrectReps = data['pushup_counts']['incorrect'] ?? 0;
            }
          });
        }
        debugPrint("Stream stopped successfully: ${response.body}");
      } else {
        debugPrint("Failed to stop stream: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Failed to stop stream: $e");
    }
  }

  /* ---------------- dialog & API ---------------- */
  void _showLogDialog() {
    bool completedAll = true;
    final TextEditingController repsCtl =
        TextEditingController(text: widget.reps.toString());

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text("Log Exercise"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text("I completed all ${widget.reps} reps"),
                value: completedAll,
                onChanged: (v) => setState(() => completedAll = v ?? true),
              ),
              if (!completedAll)
                TextField(
                  controller: repsCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Reps completed",
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                "Duration: ${_formatTime(_seconds)}",
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(ctx),
            ),
            ElevatedButton(
              child: const Text("Create Log"),
              onPressed: () async {
                final repsDone = completedAll
                    ? widget.reps
                    : int.tryParse(repsCtl.text) ?? -1;
                if (!_validateReps(repsDone, completedAll)) return;
                Navigator.pop(ctx);
                await _submitLog(repsDone);
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _validateReps(int repsDone, bool completedAll) {
    if (repsDone < 0 || repsDone > widget.reps) {
      _showSnack("Reps must be between 0 and ${widget.reps}");
      return false;
    }
    if (!completedAll && repsDone == widget.reps) {
      _showSnack("Uncheck 'completed all' or adjust reps");
      return false;
    }
    return true;
  }

  Future<void> _submitLog(int repsDone) async {
    final res = await ApiService.logExercise(
      firebaseUid: widget.data["uid"],
      exerciseId: widget.data["exercise_id"],
      actualReps: repsDone,
      actualDurationSec: _seconds,
      totalReps: _totalReps,
      correctReps: _correctReps,
      incorrectReps: _incorrectReps,
    );

    if (mounted) { // Check mounted before showing snackbar
      _showSnack(res.message, isError: res.status != "success", durationSec: 3);
      if (mounted) Navigator.pop(context); // Also check mounted here
    }
  }

  void _showSnack(String msg, {bool isError = false, int durationSec = 2}) {
    if (!mounted) return; // Important: ensure context is still valid
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: Duration(seconds: durationSec),
      ),
    );
  }

  /* ---------------- UI ---------------- */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 110.w, vertical: 24.h),
              child: Column(
                children: [
                  _inSession ? _livePanel() : _readyPanel(),
                  const Spacer(),
                  _buildBottomButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() => Stack(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.zero),
            child: SizedBox(
              height: 0.35.sh,
              width: double.infinity,
              child: Image.asset(_meta['imagePath'], fit: BoxFit.cover),
            ),
          ),
          SafeArea(
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Positioned(
            left: 24,
            bottom: 16,
            child: Text(
              '${widget.exerciseName} (x ${widget.reps})',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w700,
                shadows: const [
                  Shadow(
                    offset: Offset(0, 2),
                    blurRadius: 6,
                    color: Colors.black45,
                  )
                ],
              ),
            ),
          ),
        ],
      );

  Widget _buildBottomButton() => SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _inSession ? _stopAndPromptLog : _start,
          child: Text(
            _inSession ? 'Done' : 'Start',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );

  Widget _readyPanel() => Column(
        children: [
          SizedBox(height: 120.h),
          Text('Are you',
              style: GoogleFonts.poppins(
                  fontSize: 200.sp,
                  color: Colors.blue[800],
                  fontWeight: FontWeight.w600)),
          Text('READY?',
              style: GoogleFonts.poppins(
                  fontSize: 400.sp,
                  color: Colors.blue[800],
                  fontWeight: FontWeight.w800)),
        ],
      );

  Widget _livePanel() {
    return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Live Video Panel
            Container(
              width: 0.8.sw,
              padding: EdgeInsets.all(16.w),
              margin: EdgeInsets.only(bottom: 24.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Stack(
                children: [
                  const Positioned(
                    top: 8,
                    left: 8,
                    child: Text(
                      'Posture Detection',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Video Feed or Placeholder Icon
                  Center(
                    child: AspectRatio(
                      aspectRatio: 4 / 3, // or 4/3 depending on your stream
                      child: Container(
                        alignment: Alignment.center,
                        child: isStreaming && _htmlViewKey != null
                            ? HtmlElementView(key: _htmlViewKey, viewType: (_htmlViewKey as ValueKey<String>).value)
                            : Icon(
                                Icons.smart_display,
                                size: 80.sp,
                                color: Colors.black87,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Timer Text
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _formatTime(_seconds),
                style: GoogleFonts.poppins(
                  fontSize: 300.sp.clamp(24.sp, 60.sp),
                  fontWeight: FontWeight.w700,
                  color: Colors.blue.shade800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ],
        ),
      );
  }

  String _formatTime(int s) =>
      '${(s ~/ 60).toString().padLeft(1, '0')}:${(s % 60).toString().padLeft(2,'0')}';
}