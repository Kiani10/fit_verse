import 'dart:io'; // For File, though XFile is preferred
import 'dart:typed_data';
import 'package:fit_verse/API/api_handler.dart'; // Ensure this path is correct
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart'; // Required for MediaType

class PictureUploadScreen extends StatefulWidget {
  final List<dynamic> images; // This might contain File, XFile, or null initially
  final String ? firebaseUid;

  const PictureUploadScreen({
    super.key,
    required this.firebaseUid,
    required this.images,
  });

  @override
  _PictureUploadScreenState createState() => _PictureUploadScreenState();
}

class _PictureUploadScreenState extends State<PictureUploadScreen> {
  bool _isLoading = false;
  // _images will now store XFile? for picked images across all platforms
  // Initialize with nulls or existing XFile/File objects converted to XFile?
  late List<XFile?> _selectedFiles; // Will store XFile objects

  @override
  void initState() {
    super.initState();
    // Initialize _selectedFiles. Convert any existing File objects to XFile.
    _selectedFiles = List<XFile?>.filled(4, null);
    for (int i = 0; i < widget.images.length && i < 4; i++) {
      if (widget.images[i] is XFile) {
        _selectedFiles[i] = widget.images[i] as XFile;
      } else if (widget.images[i] is File) {
        // Convert File to XFile for unified handling
        _selectedFiles[i] = XFile((widget.images[i] as File).path);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor, // Use theme color for consistency
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Upload Pictures',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              children: [
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: 4, // Fixed at 4 images
                  itemBuilder: (context, index) {
                    return _buildImageCard(index);
                  },
                ),
                const SizedBox(height: 24),
                _buildSaveButton(size.width),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black45,
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
  }

  // Helper to build an individual image card in the grid
  Widget _buildImageCard(int index) {
    return AspectRatio(
      aspectRatio: 1,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            // Image Area
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Container(
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: _buildImageWidget(index) ??
                      Icon(
                        Icons.image,
                        size: 80,
                        color: Colors.grey[600],
                      ),
                ),
              ),
            ),
            // Action Bar for camera, gallery, and delete
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                color: Colors.grey[200],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    icon: const Icon(Icons.camera_alt),
                    onPressed: () => _pickImage(index, ImageSource.camera),
                  ),
                  IconButton(
                    icon: const Icon(Icons.photo_library),
                    onPressed: () => _pickImage(index, ImageSource.gallery),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteImage(index),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper to display the image from XFile (works for web, mobile, desktop)
  Widget? _buildImageWidget(int index) {
    if (_selectedFiles[index] != null) {
      return FutureBuilder<Uint8List>(
        future: _selectedFiles[index]!.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
            return Image.memory(
              snapshot.data!,
              fit: BoxFit.cover,
            );
          } else if (snapshot.hasError) {
            return const Center(child: Icon(Icons.error, color: Colors.red));
          }
          return const Center(child: CircularProgressIndicator()); // Loading indicator
        },
      );
    }
    return null; // If no image selected
  }

  void _pickImage(int index, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);

      if (pickedFile != null) {
        setState(() {
          _selectedFiles[index] = pickedFile; // Store the XFile directly
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: ${e.toString()}')),
      );
    }
  }

  void _deleteImage(int index) {
    setState(() {
      _selectedFiles[index] = null; // Set the XFile to null to clear
    });
  }

  Widget _buildSaveButton(double width) {
    return SizedBox(
      width: width * 0.9,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor, // Use theme color
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: _isLoading ? null : _saveImages, // Disable when loading
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Text(
                'Save Pictures',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
              ),
      ),
    );
  }

  Future<void> _saveImages() async {
    setState(() => _isLoading = true);

    try {
      // Pass the list of XFile? directly to the API service
      final bool success = await ApiService.saveStudentImages(
        firebaseUid: widget.firebaseUid!,
        images: _selectedFiles, // Pass the list of XFile?
      );

      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              success ? 'Images saved successfully!' : 'Failed to save images.'),
        ),
      );
      if (success) {
        Navigator.pop(context, true); // Pop with a success indicator if needed
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving images: ${e.toString()}')),
      );
    }
  }
  
}
