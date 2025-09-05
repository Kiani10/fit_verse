import 'package:fit_verse/API/api_handler.dart';
import 'package:fit_verse/utils/colors.dart';
import 'package:flutter/material.dart';

class UserProfileScreen extends StatefulWidget {
  final String firebaseUid;
  const UserProfileScreen({super.key, required this.firebaseUid});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  String gender = 'Male';
  final List<String> genderOptions = ['Male', 'Female', 'Other'];

  bool isLoading = true;
  bool isModified = false;

  // Initial data for comparison
  String? _originalFirstName, _originalLastName, _originalGender;
  String? _originalAge, _originalWeight;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final response = await ApiService.fetchUserProfile(widget.firebaseUid);
    if (response.status == "success" && response.data != null) {
      final data = response.data;
      print(data);
      setState(() {
        firstNameController.text = _originalFirstName = data['first_name'];
        lastNameController.text = _originalLastName = data['last_name'];
        gender = _originalGender = _capitalize(data['gender']);
        ageController.text = _originalAge = data['age'].toString();
        weightController.text = _originalWeight = data['weight'].toString();
        isLoading = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${response.message}")),
      );
      setState(() => isLoading = false);
    }
  }

  String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1).toLowerCase();
  }

  void _checkForChanges() {
    setState(() {
      isModified = firstNameController.text != _originalFirstName ||
          lastNameController.text != _originalLastName ||
          gender != _originalGender ||
          ageController.text != _originalAge ||
          weightController.text != _originalWeight;
    });
  }

  Future<void> _updateUserProfile() async {
    final response = await ApiService.upsertUserProfile({
      "firebase_uid": widget.firebaseUid,
      "first_name": firstNameController.text.trim(),
      "last_name": lastNameController.text.trim(),
      "gender": gender,
      "age": int.tryParse(ageController.text) ?? 18,
      "weight": double.tryParse(weightController.text) ?? 70.0,
    });

    if (response.status == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Profile updated successfully!")),
      );
      setState(() => isModified = false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ ${response.message}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Profile"),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    CircleAvatar(
                      backgroundImage:
                          const AssetImage('assets/images/man.png'),
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                    ),
                    const SizedBox(height: 20),

                    // First Name
                    TextFormField(
                      controller: firstNameController,
                      onChanged: (_) => _checkForChanges(),
                      decoration: const InputDecoration(
                        labelText: "First Name",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Last Name
                    TextFormField(
                      controller: lastNameController,
                      onChanged: (_) => _checkForChanges(),
                      decoration: const InputDecoration(
                        labelText: "Last Name",
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Gender
                    DropdownButtonFormField<String>(
                      value: gender,
                      items: genderOptions.map((g) {
                        return DropdownMenuItem(value: g, child: Text(g));
                      }).toList(),
                      onChanged: (val) {
                        gender = val!;
                        _checkForChanges();
                      },
                      decoration: const InputDecoration(
                        labelText: "Gender",
                        prefixIcon: Icon(Icons.wc),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Age
                    TextFormField(
                      controller: ageController,
                      onChanged: (_) => _checkForChanges(),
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
                      onChanged: (_) => _checkForChanges(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Weight (kg)",
                        prefixIcon: Icon(Icons.monitor_weight),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Update Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text("Update Profile"),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0xFF27A243),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: isModified ? _updateUserProfile : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
