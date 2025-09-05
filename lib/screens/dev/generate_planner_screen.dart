import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FitnessPlannerScreen extends StatefulWidget {
  const FitnessPlannerScreen({super.key});

  @override
  State<FitnessPlannerScreen> createState() => _FitnessPlannerScreenState();
}

class _FitnessPlannerScreenState extends State<FitnessPlannerScreen> {
  final ageController = TextEditingController();
  final weightController = TextEditingController();
  final daysController = TextEditingController(text: "30");
  final targetGainController = TextEditingController(text: "2");

  String bodyPart = "full body";
  bool isIncluded = false;
  String? firebaseUid;
  bool isLoading = true;

  final List<String> bodyParts = [
    "full body",
    "chest",
    "shoulder",
    "legs",
    "abs"
  ];

  @override
  void initState() {
    super.initState();
    _loadUserAndProfile();
  }

  Future<void> _loadUserAndProfile() async {
    final prefs = await SharedPreferences.getInstance();
    firebaseUid = prefs.getString('firebase_uid');

    if (firebaseUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Firebase UID not found")),
      );
      return;
    }

    final response = await ApiService.fetchUserProfile(firebaseUid!);
    if (response.status == "success" && response.data != null) {
      final data = response.data;
      ageController.text = data["age"].toString();
      weightController.text = data["weight"].toString();
    }

    setState(() => isLoading = false);
  }

  Future<void> _submit() async {
    if (firebaseUid == null) return;

    final response = await ApiService.generateFitnessPlan({
      "firebase_uid": firebaseUid,
      "age": int.tryParse(ageController.text) ?? 18,
      "weight": double.tryParse(weightController.text) ?? 70.0,
      "target_muscle_gain_kg":
          double.tryParse(targetGainController.text) ?? 2.0,
      "days": int.tryParse(daysController.text) ?? 30,
      "body_part": bodyPart,
      "isIncluded": isIncluded
    });

    if (response.status == "success") {
      final id = response.data["planner_id"];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Planner generated (ID: $id)")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ ${response.message}")),
      );
    }
  }

  @override
  void dispose() {
    ageController.dispose();
    weightController.dispose();
    daysController.dispose();
    targetGainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Generate Fitness Plan"),
        backgroundColor: primaryColor,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Age
                    TextFormField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Age",
                        prefixIcon: Icon(Icons.cake),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Weight
                    TextFormField(
                      controller: weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Weight (kg)",
                        prefixIcon: Icon(Icons.monitor_weight),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Target Gain
                    TextFormField(
                      controller: targetGainController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Target Muscle Gain (kg)",
                        prefixIcon: Icon(Icons.fitness_center),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Days
                    TextFormField(
                      controller: daysController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Plan Duration (Days)",
                        prefixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Body Part Dropdown
                    DropdownButtonFormField<String>(
                      value: bodyPart,
                      items: bodyParts.map((part) {
                        return DropdownMenuItem(value: part, child: Text(part));
                      }).toList(),
                      onChanged: (val) => setState(() => bodyPart = val!),
                      decoration: const InputDecoration(
                        labelText: "Target Body Part",
                        prefixIcon: Icon(Icons.accessibility_new),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // isIncluded Switch
                    SwitchListTile(
                      title: const Text("Start Today?"),
                      value: isIncluded,
                      onChanged: (val) => setState(() => isIncluded = val),
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.send),
                        label: const Text("Generate Plan"),
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xFF27A243),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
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
