
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loginpagefordatingapp/View/interest_question.dart';
import 'package:loginpagefordatingapp/services/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? profileImage;
  List<File> galleryImages = [];

  final picker = ImagePicker();
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final storageService = StorageService();

  List<String> interests = [
    'Chinese',
    'Indian',
    'Travel',
    'Music',
    'Reading'
  ];

  bool isUploading = false;

  // Pick and upload profile image
  Future<void> pickProfileImage() async {
    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile == null) return;

      final file = File(pickedFile.path);

      setState(() {
        profileImage = file;
        isUploading = true;
      });

      final imageUrl =
          await storageService.uploadProfileImage(file);

      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            imageUrl != null
                ? 'Profile photo uploaded successfully!'
                : 'Profile photo upload failed. Check Firebase Storage.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      debugPrint('Profile image error: $e');
    }
  }

  // Pick and upload gallery image
  Future<void> pickGalleryImage() async {
    if (galleryImages.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 6 photos allowed'),
        ),
      );
      return;
    }

    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile == null) return;

      final file = File(pickedFile.path);

      setState(() {
        galleryImages.add(file);
        isUploading = true;
      });

      final imageUrl =
          await storageService.uploadGalleryImage(file);

      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            imageUrl != null
                ? 'Gallery photo uploaded successfully!'
                : 'Gallery photo upload failed.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      debugPrint('Gallery image error: $e');
    }
  }

  String formatInterests(List<String> list) {
    if (list.isEmpty) return 'No interests yet';
    if (list.length == 1) return list[0];

    return '${list.sublist(0, list.length - 1).join(', ')} and ${list.last}';
  }

  // Save details and continue
  Future<void> saveAndContinue() async {
    if (nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your full name'),
        ),
      );
      return;
    }

    setState(() {
      isUploading = true;
    });

    try {
      await storageService.saveProfileDetails(
        name: nameController.text.trim(),
        bio: bioController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const QuestionScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save profile: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E88E5),

      appBar: AppBar(
        title: const Text(
          'Profile Setup',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.close,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            // Profile Photo
            GestureDetector(
              onTap: isUploading ? null : pickProfileImage,

              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 70,
                    backgroundColor: Colors.white,
                    backgroundImage: profileImage != null
                        ? FileImage(profileImage!)
                        : null,
                    child: profileImage == null
                        ? const Icon(
                            Icons.add_a_photo,
                            size: 40,
                            color: Color(0xFF1E88E5),
                          )
                        : null,
                  ),

                  if (isUploading)
                    const CircularProgressIndicator(
                      color: Colors.white,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Name
            _buildTextField(
              'Full Name',
              nameController,
              Icons.person_outline,
            ),

            const SizedBox(height: 18),

            // Bio
            _buildTextField(
              'Bio',
              bioController,
              Icons.description,
              maxLines: 3,
            ),

            const SizedBox(height: 30),

            // Interests
            Row(
              children: [
                const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    formatInterests(interests),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Gallery title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Your Photos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  icon: const Icon(
                    Icons.add_circle,
                    color: Colors.white,
                  ),
                  onPressed: isUploading
                      ? null
                      : pickGalleryImage,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Gallery grid
            GridView.builder(
              itemCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),

              itemBuilder: (context, index) {
                if (index < galleryImages.length) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      galleryImages[index],
                      fit: BoxFit.cover,
                    ),
                  );
                }

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white24,
                    ),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white60,
                    size: 32,
                  ),
                );
              },
            ),

            const SizedBox(height: 40),

            // Next button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1E88E5),
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 8,
                ),

                onPressed: isUploading
                    ? null
                    : saveAndContinue,

                child: isUploading
                    ? const CircularProgressIndicator()
                    : const Text(
                        'Next',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,

      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
      ),

      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Colors.white60,
        ),
        prefixIcon: Icon(
          icon,
          color: Colors.white70,
          size: 24,
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.15),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.white,
            width: 2,
          ),
        ),

        contentPadding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 18,
        ),
      ),
    );
  }
}
