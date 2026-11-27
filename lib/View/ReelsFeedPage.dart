// ReelsFeedPage.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';

class ReelsFeedPage extends StatefulWidget {
  final String? initialReelDocId; 
  final String? initialReelOwnerUid;
  const ReelsFeedPage({super.key, this.initialReelDocId, this.initialReelOwnerUid});

  @override
  State<ReelsFeedPage> createState() => _ReelsFeedPageState();
}

class _ReelsFeedPageState extends State<ReelsFeedPage> {
  PageController? _pageController;
  List<QueryDocumentSnapshot>? docs;
  Map<int, VideoPlayerController> controllers = {};
  int currentIndex = 0;
  StreamSubscription<QuerySnapshot>? _sub;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    // We'll listen to a global collection for feed
    _sub = FirebaseFirestore.instance
        .collection('reels_global')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      docs = snapshot.docs;
      _ensureControllers();
      setState(() {});
      // if initialReelDocId is provided, jump to its index
      if (widget.initialReelDocId != null && widget.initialReelOwnerUid != null) {
        final targetId = '${widget.initialReelOwnerUid}_${widget.initialReelDocId}';
        final idx = docs!.indexWhere((d) => d.id == targetId);
        if (idx != -1) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _pageController?.jumpToPage(idx);
          });
        }
      }
    });
  }

  void _ensureControllers() {
    if (docs == null) return;
    for (var i = 0; i < docs!.length; i++) {
      if (controllers[i] != null) continue;
      final data = docs![i].data() as Map<String, dynamic>;
      final url = data['videoUrl'] as String?;
      if (url == null) continue;
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      controller.initialize().then((_) {
        // start playing the first video only
        if (i == currentIndex) {
          controller.play();
          controller.setLooping(true);
        }
        setState(() {});
      });
      controllers[i] = controller;
    }
    // clean up extras
    final keys = controllers.keys.toList();
    for (var k in keys) {
      if (k >= docs!.length) {
        controllers[k]?.dispose();
        controllers.remove(k);
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    for (var c in controllers.values) {
      c.dispose();
    }
    _pageController?.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    // pause previous
    controllers[currentIndex]?.pause();
    currentIndex = index;
    // play new
    final newController = controllers[index];
    if (newController != null && newController.value.isInitialized) {
      newController.play();
      newController.setLooping(true);
    } else {
      // initialize if not yet
      final data = docs?[index].data() as Map<String, dynamic>?;
      final url = data?['videoUrl'] as String?;
      if (url != null) {
        final c = VideoPlayerController.networkUrl(Uri.parse(url));
        c.initialize().then((_) {
          c.play();
          c.setLooping(true);
          controllers[index] = c;
          setState(() {});
        });
      }
    }

    // (Optional) increment view count in Firestore (throttle in production)
    final doc = docs?[index];
    if (doc != null) {
      final ref = FirebaseFirestore.instance.collection('reels_global').doc(doc.id);
      ref.update({'views': FieldValue.increment(1)});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (docs == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (docs!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reels')),
        body: const Center(child: Text('No reels yet.')),
      );
    }

    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: docs!.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          final data = docs![index].data() as Map<String, dynamic>;
          final controller = controllers[index];
          return _buildVideoItem(context, index, controller, data);
        },
      ),
    );
  }

  Widget _buildVideoItem(BuildContext context, int index, VideoPlayerController? controller, Map<String, dynamic> data) {
    return Stack(
      children: [
        Positioned.fill(
          child: controller != null && controller.value.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                )
              : data['thumbnailUrl'] != null
                  ? Image.network(data['thumbnailUrl'], fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                  : Container(color: Colors.black),
        ),
        // tap to pause/play (placed behind overlay buttons so taps on buttons work)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (controller == null || !controller.value.isInitialized) return;
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
              setState(() {});
            },
          ),
        ),
        // top-left: owner/caption
        Positioned(
          left: 12,
          bottom: 120,
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.65,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['caption'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 8),
                Text(
                  'Views: ${data['views'] ?? 0}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        // right-side action buttons
        Positioned(
          right: 12,
          bottom: 120,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _actionButton(Icons.favorite, '${data['likes'] ?? 0}', onTap: () {
                // like increment (demo)
                FirebaseFirestore.instance.collection('reels_global').doc(docs![index].id).update({'likes': FieldValue.increment(1)});
              }),
              const SizedBox(height: 16),
              _actionButton(Icons.comment, 'Comment', onTap: () {
                // open comment sheet (not implemented)
              }),
              const SizedBox(height: 16),
              _actionButton(Icons.share, 'Share', onTap: () {
                // share logic
              }),
            ],
          ),
        ),
        Positioned(
          top: 48,
          left: 12,
          child: SafeArea(
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionButton(IconData icon, String text, {VoidCallback? onTap}) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
        const SizedBox(height: 6),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
