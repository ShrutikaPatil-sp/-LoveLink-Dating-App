import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';
import 'interest_question.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final StorageService _storageService = StorageService();
  File? profileImage;
  List<File> galleryImages = [];
  final picker = ImagePicker();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final bioController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final locationController = TextEditingController();
  final professionController = TextEditingController();
  String? selectedGender;

  bool loading = false;

  Future pickProfileImage() async {
    final image = await _storageService.pickImage(ImageSource.gallery);
    if (image != null) setState(() => profileImage = image);
  }

  Future pickGalleryImage() async {
    if (galleryImages.length >= 6) return;
    final image = await _storageService.pickImage(ImageSource.gallery);
    if (image != null) setState(() => galleryImages.add(image));
  }

  Future uploadAndSave() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (profileImage == null ||
        nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        ageController.text.isEmpty ||
        selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill the required fields")));
      return;
    }

    setState(() => loading = true);

    try {
      // 1. Upload Profile Photo
      final profileUrl = await _storageService.uploadProfileImage(profileImage!);
      debugPrint("📸 Profile image upload result: $profileUrl");
      if (profileUrl == null) {
        debugPrint("⚠️ Profile image upload FAILED - check Firebase Storage is enabled & rules allow writes");
      }
      
      // 2. Upload Gallery Photos
      List<String> galleryUrls = [];
      for (var file in galleryImages) {
        final url = await _storageService.uploadGalleryImage(file);
        if (url != null) galleryUrls.add(url);
      }
      debugPrint("🖼️ Gallery uploads: ${galleryUrls.length}/${galleryImages.length} succeeded");

      // 3. Save to Firestore
      await FirestoreService().saveProfile(
        name: nameController.text,
        email: emailController.text,
        bio: bioController.text,
        age: ageController.text,
        height: heightController.text,
        gender: selectedGender!,
        location: locationController.text,
        profession: professionController.text,
        profileUrl: profileUrl ?? '',
        photos: galleryUrls,
      );

      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const QuestionScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error saving profile: $e")));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryGradient = LinearGradient(
      colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Create Profile", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Photo Picker
                Center(
                  child: GestureDetector(
                    onTap: pickProfileImage,
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(shape: BoxShape.circle, gradient: primaryGradient),
                          child: CircleAvatar(
                            radius: 65,
                            backgroundColor: Colors.white,
                            backgroundImage: profileImage != null ? FileImage(profileImage!) : null,
                            child: profileImage == null ? Icon(Icons.add_a_photo, size: 40, color: theme.colorScheme.primary) : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: theme.colorScheme.primary,
                            child: const Icon(Icons.edit, size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                _buildLabel("Full Name*"),
                _buildTextField(nameController, "John Doe", Icons.person_outline),
                const SizedBox(height: 20),

                _buildLabel("Email Address*"),
                _buildTextField(emailController, "john@example.com", Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Age*"),
                          _buildTextField(ageController, "24", Icons.cake_outlined, keyboardType: TextInputType.number),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Height (cm)"),
                          _buildTextField(heightController, "175", Icons.height),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildLabel("Gender*"),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  items: ["Male", "Female", "Other"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (v) => setState(() => selectedGender = v),
                  decoration: _inputDecoration("Select Gender", Icons.wc),
                ),
                const SizedBox(height: 20),

                _buildLabel("Profession"),
                _buildTextField(professionController, "Software Engineer", Icons.work_outline),
                const SizedBox(height: 20),

                _buildLabel("Location"),
                _buildTextField(locationController, "New York, USA", Icons.location_on_outlined),
                const SizedBox(height: 20),

                _buildLabel("Bio"),
                _buildTextField(bioController, "Tell us about yourself...", Icons.description_outlined, maxLines: 3),
                const SizedBox(height: 30),

                // Gallery Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel("Showcase Your Life (Max 6)"),
                    IconButton(
                      icon: Icon(Icons.add_circle, color: theme.colorScheme.primary, size: 28),
                      onPressed: pickGalleryImage,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  itemCount: 6,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    if (index < galleryImages.length) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(galleryImages[index], fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                          ),
                          Positioned(
                            top: 5,
                            right: 5,
                            child: GestureDetector(
                              onTap: () => setState(() => galleryImages.removeAt(index)),
                              child: const CircleAvatar(radius: 10, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 12, color: Colors.white)),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return GestureDetector(
                        onTap: pickGalleryImage,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Icon(Icons.add_photo_alternate_outlined, color: Colors.grey.shade400),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),

          // Bottom Button
          Positioned(
            bottom: 30,
            left: 24,
            right: 24,
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), gradient: primaryGradient, boxShadow: [
                BoxShadow(color: theme.colorScheme.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
              ]),
              child: ElevatedButton(
                onPressed: loading ? null : uploadAndSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: loading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text("Complete Setup", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {TextInputType? keyboardType, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.inter(),
      decoration: _inputDecoration(hint, icon),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey.shade400),
      filled: true,
      fillColor: Colors.grey.shade50,
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5)),
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
    );
  }
}

