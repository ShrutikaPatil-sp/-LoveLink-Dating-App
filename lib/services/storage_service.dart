
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class StorageService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<File> _saveLocalImage(File imageFile, String type) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User is not logged in');
    }

    final directory = await getApplicationDocumentsDirectory();
    final imageDirectory =
        Directory('${directory.path}/user_images/${user.uid}');

    if (!await imageDirectory.exists()) {
      await imageDirectory.create(recursive: true);
    }

    final fileName =
        '${type}_${DateTime.now().millisecondsSinceEpoch}${p.extension(imageFile.path)}';

    final savedFile = await imageFile.copy(
      '${imageDirectory.path}/$fileName',
    );

    return savedFile;
  }

  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final savedFile = await _saveLocalImage(imageFile, 'profile');
      final localPath = savedFile.path;

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'profilePhoto': localPath,
        'image': localPath,
      }, SetOptions(merge: true));

      return localPath;
    } catch (e) {
      print('Local profile save error: $e');
      return null;
    }
  }

  Future<String?> uploadGalleryImage(File imageFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final savedFile = await _saveLocalImage(imageFile, 'gallery');
      final localPath = savedFile.path;

      await _firestore.collection('users').doc(user.uid).set({
        'galleryPhotos': FieldValue.arrayUnion([localPath]),
      }, SetOptions(merge: true));

      return localPath;
    } catch (e) {
      print('Local gallery save error: $e');
      return null;
    }
  }

  Future<void> saveProfileDetails({
    required String name,
    required String bio,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name,
      'aboutYourself': bio,
    }, SetOptions(merge: true));
  }

  Future<File?> pickImage(ImageSource source) async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (pickedFile == null) return null;
    return File(pickedFile.path);
  }

  Future<void> deleteImage(
    String imagePath, {
    bool isProfile = false,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }

      final userRef = _firestore.collection('users').doc(user.uid);

      if (isProfile) {
        await userRef.set({
          'profilePhoto': FieldValue.delete(),
          'image': FieldValue.delete(),
        }, SetOptions(merge: true));
      } else {
        await userRef.set({
          'galleryPhotos': FieldValue.arrayRemove([imagePath]),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      print('Delete local image error: $e');
    }
  }
}
