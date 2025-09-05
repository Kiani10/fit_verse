import 'dart:convert';
import 'dart:typed_data';
import 'package:fit_verse/models/mains.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart'; // Required for MediaType


class ApiService {
  static const String baseUrl = "http://192.168.100.192:5000";
  //static const String baseUrl = "http://127.0.0.1:5000";


  /// POST: Create or Update User Profile
  static Future<ApiResponse> upsertUserProfile(
      Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/user/upsert');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
          status: "error", message: "Something went wrong: $e", data: null);
    }
  }

  /// GET: Fetch User Profile by Firebase UID
  static Future<ApiResponse> fetchUserProfile(String firebaseUid) async {
    final url = Uri.parse('$baseUrl/user/get?firebase_uid=$firebaseUid');

    try {
      final response = await http.get(url);

      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
          status: "error", message: "Failed to fetch user: $e", data: null);
    }
  }

  /// POST: Generate Fitness Plan
  static Future<ApiResponse> generateFitnessPlan(
      Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl/fitness/generate');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to generate fitness plan: $e",
        data: null,
      );
    }
  }

  /// GET: Fetch fitness planner details by date
  static Future<ApiResponse> fetchFitnessPlanDetails({
    required String firebaseUid,
    required String date, // Format: "YYYY-MM-DD"
  }) async {
    final url = Uri.parse(
        '$baseUrl/fitness/details?firebase_uid=$firebaseUid&date=$date');

    try {
      final response = await http.get(url);
      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to fetch plan: $e",
        data: null,
      );
    }
  }

  /// POST: Update meal completion status (breakfast/lunch/dinner)
  static Future<ApiResponse> updateMealStatus({
    required int plannerId,
    required int dayNumber,
    required String mealType, // "breakfast", "lunch", "dinner"
    required bool value,
  }) async {
    final url = Uri.parse('$baseUrl/fitness/update-meal-status');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "planner_id": plannerId,
          "day_number": dayNumber,
          "meal_type": mealType,
          "value": value,
        }),
      );

      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to update meal status: $e",
        data: null,
      );
    }
  }

  /// POST: Log completed exercise
  /// POST: Log completed exercise (reps *and* duration now both required)
  static Future<ApiResponse> logExercise({
    required String firebaseUid,
    required int exerciseId,
    required int actualReps, // ← now mandatory
    required int actualDurationSec, // ← now mandatory
    required int totalReps,     // New: Mandatory parameter for total reps
    required int correctReps,   // New: Mandatory parameter for correct reps
    required int incorrectReps, // New: Mandatory parameter for incorrect reps
    String? note,
  }) async {
    // lightweight sanity check
    if (actualReps < 0 || actualDurationSec <= 0) {
      return ApiResponse(
        status: "error",
        message: "Reps must be ≥ 0 and duration must be > 0 seconds",
        data: null,
      );
    }

    final url = Uri.parse('$baseUrl/fitness/exercise/log');

    try {
      final body = {
        "firebase_uid": firebaseUid,
        "exercise_id": exerciseId,
        "actual_reps": actualReps,
        "actual_duration_sec": actualDurationSec,
        "total_reps":totalReps,
        "correct_reps":correctReps,
        "incorrect_reps":incorrectReps,
        if (note != null && note.isNotEmpty) "note": note,
      };

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to log exercise: $e",
        data: null,
      );
    }
  }

  /// GET /analytics/exercise   ?firebase_uid=...&range=daily|weekly
  static Future<ApiResponse> fetchExerciseAnalytics({
    required String firebaseUid,
    String range = "weekly", // "daily" or "weekly"
  }) async {
    final url = Uri.parse(
        '$baseUrl/analytics/exercise?firebase_uid=$firebaseUid&range=$range');

    try {
      final res = await http.get(url);
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
          status: "error",
          message: "Failed to fetch exercise analytics: $e",
          data: null);
    }
  }

  /// GET /analytics/diet   ?firebase_uid=...&range=daily|weekly
  static Future<ApiResponse> fetchDietAnalytics({
    required String firebaseUid,
    String range = "weekly",
  }) async {
    final url = Uri.parse(
        '$baseUrl/analytics/diet?firebase_uid=$firebaseUid&range=$range');

    try {
      final res = await http.get(url);
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
          status: "error",
          message: "Failed to fetch diet analytics: $e",
          data: null);
    }
  }

  /* -----------------------------------------------------------------
   FITNESS HISTORY  (exercise + diet combined, day-by-day)
   -----------------------------------------------------------------*/

  /// GET /fitness/history?firebase_uid=...&days=7
  static Future<ApiResponse> fetchHistory({
    required String firebaseUid,
    int days = 7, // default last 7 days
  }) async {
    final url = Uri.parse(
      '$baseUrl/fitness/history?firebase_uid=$firebaseUid&days=$days',
    );

    try {
      final response = await http.get(url);
      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to fetch history: $e",
        data: null,
      );
    }
  }

  /// GET: Check if user profile exists based on Firebase UID
  static Future<ApiResponse> checkUserExists(String firebaseUid) async {
    final url = Uri.parse('$baseUrl/user/exists?firebase_uid=$firebaseUid');

    try {
      final response = await http.get(url);

      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to check user existence: $e",
        data: null,
      );
    }
  }

  /// GET: Summary analytics (exercise + diet per day)
  static Future<ApiResponse> fetchSummaryAnalytics(String firebaseUid) async {
    final url =
        Uri.parse('$baseUrl/analytics/summary?firebase_uid=$firebaseUid');

    try {
      final response = await http.get(url);
      final Map<String, dynamic> json = jsonDecode(response.body);
      return ApiResponse.fromJson(json);
    } catch (e) {
      return ApiResponse(
        status: "error",
        message: "Failed to fetch summary analytics: $e",
        data: null,
      );
    }
  }
    static Future<bool> saveStudentImages({
    required String firebaseUid,
    required List<XFile?> images,
  }) async {
    try {
      // The backend endpoint for saving images
      final url = Uri.parse('$baseUrl/image/save_images');
      var request = http.MultipartRequest('POST', url);

      // Add student_id as a form field, as expected by the backend
      request.fields['student_id'] = firebaseUid;

      // Add each non-null image as a multipart file under the 'files' field name
      for (int i = 0; i < images.length; i++) {
        final XFile? imageFile = images[i];
        if (imageFile != null) {
          final Uint8List bytes = await imageFile.readAsBytes();

          String? mimeType;
          if (imageFile.name.toLowerCase().endsWith('.png')) {
            mimeType = 'image/png';
          } else if (imageFile.name.toLowerCase().endsWith('.jpg') || imageFile.name.toLowerCase().endsWith('.jpeg')) {
            mimeType = 'image/jpeg';
          } else if (imageFile.name.toLowerCase().endsWith('.gif')) {
            mimeType = 'image/gif';
          } else {
            mimeType = 'application/octet-stream'; // Fallback
          }

          request.files.add(
            // Use 'files' as the field name, matching backend's request.files.getlist('files')
            http.MultipartFile.fromBytes(
              'files', // This is the field name the backend expects for the list of files
              bytes,
              filename: imageFile.name, // Original filename
              contentType: MediaType.parse(mimeType),
            ),
          );
        }
      }

      // Send the request
      var response = await request.send();

      // Read response for debugging or further processing
      String responseBody = await response.stream.bytesToString();
      print('Image upload response status: ${response.statusCode}');
      print('Image upload response body: $responseBody');

      // Check if the upload was successful based on status code and backend's success key
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(responseBody);
        return jsonResponse['message'] == 'Images and encodings updated'; // More robust check
      } else {
        print('Image upload failed with status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error saving images: $e');
      return false;
    }
  }
   static Future<List<Map<String, dynamic>>> getStudentImages(String regNo) async {
    final url = Uri.parse('$baseUrl/image/get_images').replace(queryParameters: {
      'reg_no': regNo,
    });

    try {
      final response = await http.get(url);
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        // Backend returns 'images' as a list
        return List<Map<String, dynamic>>.from(jsonResponse['images'] ?? []);
      } else {
        print('Failed to load images: ${jsonResponse['error'] ?? response.body}');
        return [];
      }
    } catch (e) {
      print('Error fetching images: $e');
      return [];
    }
  }
}