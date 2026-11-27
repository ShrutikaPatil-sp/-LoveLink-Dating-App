import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:animate_do/animate_do.dart';

class DatingVideosPage extends StatefulWidget {
  const DatingVideosPage({super.key});

  @override
  State<DatingVideosPage> createState() => _DatingVideosPageState();
}

class _DatingVideosPageState extends State<DatingVideosPage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF87CEEB), Color(0xFF00BFFF), Colors.white], // Sky to Deep Blue
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            "Dating Tips",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 22,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF40C4FF), Color(0xFF0288D1)], // Light Blue → Deep Blue
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('admn_videos')
              .orderBy('created_at', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off, size: 60, color: Colors.blueAccent),
                    SizedBox(height: 16),
                    Text("Connection Error", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("Please check your internet", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(
                child: FadeIn(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.ondemand_video, size: 90, color: Colors.blue.shade400),
                      const SizedBox(height: 24),
                      const Text(
                        "No Videos Yet",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Admin is preparing something special!",
                        style: TextStyle(color: Colors.blue.shade700, fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      Icon(Icons.auto_awesome, size: 40, color: Colors.cyan.shade600),
                    ],
                  ),
                ),
              );
            }

            final videos = snapshot.data!.docs;

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              itemCount: videos.length,
              itemBuilder: (context, index) {
                final doc = videos[index];
                final data = doc.data() as Map<String, dynamic>;

                final title = data['video_name'] ?? 'Love Tip';
                final expert = data['expert_name'] ?? 'Dating Coach';
                final description = data['description'] ?? 'Watch to learn more!';
                final url = data['url'] ?? '';
                final videoId = YoutubePlayer.convertUrlToId(url) ?? '';

                final thumbnail = videoId.isNotEmpty
                    ? 'https://img.youtube.com/vi/$videoId/maxresdefault.jpg'
                    : 'https://via.placeholder.com/480x270/E3F2FD/2196F3?text=No+Preview';

                return FadeInUp(
                  duration: Duration(milliseconds: 400 + (index * 80)),
                  child: _buildVideoCard(
                    title: title,
                    expert: expert,
                    description: description,
                    thumbnail: thumbnail,
                    videoId: videoId,
                    url: url,
                    timestamp: data['created_at'],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildVideoCard({
    required String title,
    required String expert,
    required String description,
    required String thumbnail,
    required String videoId,
    required String url,
    required Timestamp? timestamp,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.blue.shade100, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: videoId.isNotEmpty
                ? () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, a1, a2) => VideoPlayerPage(
                          videoUrl: url,
                          title: title,
                          expert: expert,
                          description: description,
                        ),
                        transitionsBuilder: (context, animation, _, child) {
                          return FadeTransition(opacity: animation, child: child);
                        },
                        transitionDuration: const Duration(milliseconds: 500),
                      ),
                    );
                  }
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                      child: Image.network(
                        thumbnail,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 200,
                          color: Colors.blue.shade50,
                          child: Icon(Icons.play_circle_outline, size: 60, color: Colors.blue.shade400),
                        ),
                      ),
                    ),
                    if (videoId.isNotEmpty)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (videoId.isNotEmpty)
                      const Positioned(
                        bottom: 16,
                        left: 16,
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.play_arrow, size: 36, color: Color(0xFF0288D1)),
                        ),
                      ),
                  ],
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: const Color(0xFF0288D1),
                            child: Text(
                              expert.isNotEmpty ? expert[0].toUpperCase() : '?',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            expert,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF0288D1),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _iconButton(Icons.favorite_border, Colors.blueAccent),
                              const SizedBox(width: 16),
                              _iconButton(Icons.comment_outlined, Colors.lightBlue),
                              const SizedBox(width: 16),
                              _iconButton(Icons.share_outlined, Colors.cyan),
                            ],
                          ),
                          Text(
                            _formatTimestamp(timestamp),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Just now';
    final date = timestamp.toDate();
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

// ==================== VIDEO PLAYER PAGE (LIGHT BLUE THEME) ====================
class VideoPlayerPage extends StatefulWidget {
  final String videoUrl;
  final String title;
  final String expert;
  final String description;

  const VideoPlayerPage({
    super.key,
    required this.videoUrl,
    required this.title,
    required this.expert,
    required this.description,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late YoutubePlayerController _controller;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    final videoId = YoutubePlayer.convertUrlToId(widget.videoUrl) ?? '';
    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false, enableCaption: true),
    )..addListener(() {
        if (mounted && !_isReady && _controller.value.isReady) {
          setState(() => _isReady = true);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(controller: _controller),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.white,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {
                  // Share video
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Player
                Container(
                  height: 240,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF40C4FF), Color(0xFF0288D1)], // Light Blue → Deep
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                    child: player,
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFF0288D1),
                            child: Text(
                              widget.expert[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            widget.expert,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF0288D1),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Text(
                          widget.description,
                          style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.6),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        "More Love Tips",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      _buildRecommendation("Flirting Like a Pro", "Dating Guru"),
                      _buildRecommendation("Texting Secrets", "Love Coach"),
                      _buildRecommendation("First Date Magic", "Charm School"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecommendation(String title, String expert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.play_circle_fill, color: Color(0xFF0288D1), size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                Text(expert, style: const TextStyle(fontSize: 12, color: Color(0xFF0288D1))),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Color(0xFF40C4FF), size: 18),
        ],
      ),
    );
  }
}