
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Future<void> saveProfile({
    required String name,
    required String email,
    required String bio,
    required String age,
    required String height,
    required String gender,
    required String location,
    required String profession,
    required String profileUrl,
    required List<String> photos,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name,
      'email': email,
      'bio': bio,
      'age': int.tryParse(age) ?? 0,
      'height': height,
      'gender': gender,
      'location': location,
      'profession': profession,
      'profilePhoto': profileUrl,
      'image': profileUrl,
      'galleryPhotos': photos,
    }, SetOptions(merge: true));
  }

  Future<void> saveInterests(Map<String, dynamic> answers) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      'interests': answers,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveAboutYourself(Map<String, dynamic> answers) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      'aboutYourself': answers,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> savePartnerPreferences(Map<String, dynamic> answers) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      'partnerPreferences': answers,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final doc = await _db.collection('users').doc(user.uid).get();
    return doc.data();
  }
}
