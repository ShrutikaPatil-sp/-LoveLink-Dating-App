// edit_profile_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/View/loginScreen.dart';
import 'package:loginpagefordatingapp/services/storage_service.dart';
import 'package:google_fonts/google_fonts.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfilePage({super.key, required this.userData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final StorageService _storageService = StorageService();
  File? newProfileImage;
  List<String> existingPhotos = [];
  List<File> newGalleryImages = [];
  bool saving = false;
  bool deleting = false;

  late TextEditingController nameController;
  late TextEditingController bioController;
  late TextEditingController ageController;
  late TextEditingController locationController;
  late TextEditingController professionController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.userData['name'] ?? "");
    bioController = TextEditingController(text: widget.userData['bio'] ?? "");
    ageController = TextEditingController(text: widget.userData['age']?.toString() ?? "");
    locationController = TextEditingController(text: widget.userData['location'] ?? "");
    professionController = TextEditingController(text: widget.userData['profession'] ?? "");
    existingPhotos = List<String>.from(widget.userData['galleryPhotos'] ?? []);
  }

  Future<void> _pickProfileImage() async {
    final file = await _storageService.pickImage(ImageSource.gallery);
    if (file != null) {
      setState(() => newProfileImage = file);
    }
  }

  Future<void> _pickGalleryImage() async {
    final file = await _storageService.pickImage(ImageSource.gallery);
    if (file != null) {
      setState(() => newGalleryImages.add(file));
    }
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => saving = true);

    try {
      String? profileUrl = widget.userData['profilePhoto'];

      // Upload profile image if changed
      if (newProfileImage != null) {
        profileUrl = await _storageService.uploadProfileImage(newProfileImage!);
      }

      // Upload new gallery images
      for (var file in newGalleryImages) {
        final url = await _storageService.uploadGalleryImage(file);
        if (url != null) {
          existingPhotos.add(url);
        }
      }

      // Update Firestore with text data
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'name': nameController.text.trim(),
        'bio': bioController.text.trim(),
        'age': int.tryParse(ageController.text.trim()) ?? 0,
        'location': locationController.text.trim(),
        'profession': professionController.text.trim(),
        'profilePhoto': profileUrl,
        'galleryPhotos': existingPhotos,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile updated successfully!")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving profile: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Edit Profile", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          if (saving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton(
              onPressed: _saveProfile,
              child: Text("Done", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Photo Section
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, spreadRadius: 2),
                      ],
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: ClipOval(
                      child: newProfileImage != null
                          ? Image.file(newProfileImage!, fit: BoxFit.cover)
                          : (widget.userData['profilePhoto'] != null
                              ? Image.network(widget.userData['profilePhoto'], fit: BoxFit.cover)
                              : const Icon(Icons.person, size: 80, color: Colors.grey)),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickProfileImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildSectionTitle("Basic Information"),
            _buildTextField("Name", nameController, Icons.person_outline),
            const SizedBox(height: 15),
            _buildTextField("Age", ageController, Icons.cake_outlined, keyboardType: TextInputType.number),
            const SizedBox(height: 15),
            _buildTextField("Profession", professionController, Icons.work_outline),
            const SizedBox(height: 15),
            _buildTextField("Location", locationController, Icons.location_on_outlined),
            const SizedBox(height: 25),

            _buildSectionTitle("Bio"),
            _buildTextField("Tell something about yourself...", bioController, Icons.description_outlined, maxLines: 4),
            const SizedBox(height: 30),

            _buildSectionTitle("Gallery"),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: existingPhotos.length + newGalleryImages.length + 1,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                if (index == existingPhotos.length + newGalleryImages.length) {
                  return GestureDetector(
                    onTap: _pickGalleryImage,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2), style: BorderStyle.none),
                      ),
                      child: Icon(Icons.add_photo_alternate_outlined, color: theme.colorScheme.primary, size: 30),
                    ),
                  );
                }

                bool isExisting = index < existingPhotos.length;
                String? url = isExisting ? existingPhotos[index] : null;
                File? file = !isExisting ? newGalleryImages[index - existingPhotos.length] : null;

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: isExisting
                          ? Image.network(url!, fit: BoxFit.cover)
                          : Image.file(file!, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 5,
                      right: 5,
                      child: GestureDetector(
                        onTap: () async {
                          if (isExisting) {
                            await _storageService.deleteImage(url!);
                            setState(() => existingPhotos.removeAt(index));
                          } else {
                            setState(() => newGalleryImages.removeAt(index - existingPhotos.length));
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close, color: Colors.white, size: 14),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 40),

            // Danger Zone
            Center(
              child: TextButton(
                onPressed: () => _showDeleteAccountDialog(context),
                child: const Text("Delete Account", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1, TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: label,
          prefixIcon: Icon(icon, color: Colors.grey.shade400, size: 22),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.5), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text("This action is permanent and cannot be undone. All your data will be wiped."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              // Implementation for actual deletion
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account deletion requested.")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}