// UploadReelPage.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class UploadReelPage extends StatefulWidget {
  const UploadReelPage({super.key});

  @override
  State<UploadReelPage> createState() => _UploadReelPageState();
}

class _UploadReelPageState extends State<UploadReelPage> {
  File? videoFile;
  bool uploading = false;
  final captionController = TextEditingController();

  Future<void> pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(seconds: 60),
    );
    if (picked != null) {
      setState(() => videoFile = File(picked.path));
    }
  }

  Future<void> recordVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 60),
    );
    if (picked != null) {
      setState(() => videoFile = File(picked.path));
    }
  }

  @override
  void dispose() {
    captionController.dispose();
    super.dispose();
  }

  Future<void> uploadVideo() async {
    if (videoFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pick a video first.')));
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please log in first.')));
      return;
    }

    setState(() => uploading = true);

    final reelId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('reels')
          .child(user.uid)
          .child('$reelId.mp4');

      await storageRef.putFile(videoFile!);
      final videoUrl = await storageRef.getDownloadURL();

      // Generate thumbnail
      final thumbPath = await VideoThumbnail.thumbnailFile(
        video: videoFile!.path,
        thumbnailPath: (await getTemporaryDirectory()).path,
        imageFormat: ImageFormat.PNG,
        maxHeight: 400,
        quality: 75,
      );
      String? thumbUrl;
      if (thumbPath != null) {
        final thumbRef = FirebaseStorage.instance
            .ref()
            .child('reels_thumbnails')
            .child(user.uid)
            .child('$reelId.png');
        await thumbRef.putFile(File(thumbPath));
        thumbUrl = await thumbRef.getDownloadURL();
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('reels')
          .doc(reelId)
          .set({
        'videoUrl': videoUrl,
        'thumbnailUrl': thumbUrl,
        'caption': captionController.text,
        'createdAt': FieldValue.serverTimestamp(),
        'likes': 0,
        'views': 0,
      });

      // Optionally add to a global collection (for global feed)
      await FirebaseFirestore.instance.collection('reels_global').doc('${user.uid}_$reelId').set({
        'videoUrl': videoUrl,
        'thumbnailUrl': thumbUrl,
        'caption': captionController.text,
        'createdAt': FieldValue.serverTimestamp(),
        'ownerUid': user.uid,
        'likes': 0,
        'views': 0,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Uploaded successfully.')));

      setState(() {
        uploading = false;
        videoFile = null;
        captionController.clear();
      });

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Reel'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: pickVideo,
                    icon: const Icon(Icons.video_library_rounded),
                    label: const Text("Pick from gallery"),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: recordVideo,
                    icon: const Icon(Icons.videocam_rounded),
                    label: const Text("Record"),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (videoFile != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade100,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.videocam),
                      const SizedBox(width: 8),
                      Expanded(child: Text(videoFile!.path.split('/').last)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => videoFile = null),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: captionController,
                decoration: const InputDecoration(labelText: 'Caption'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              uploading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: uploadVideo,
                      icon: const Icon(Icons.cloud_upload_rounded),
                      label: const Text("Upload Reel"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
