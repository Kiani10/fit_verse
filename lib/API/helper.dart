import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveFirebaseUid(String uid) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('firebase_uid', uid);
}

Future<String?> getFirebaseUid() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('firebase_uid');
}
