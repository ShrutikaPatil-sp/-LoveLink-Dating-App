import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/View/chatscreen.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key, required this.receiverId});

  final String receiverId;

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Messages",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.black54),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUid)
            .collection('connections')
            .where('status', isEqualTo: 'accepted')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return _buildShimmerList();
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final filteredConnections = snapshot.data!.docs.where((c) => c['friendId'] != currentUid).toList();

          if (filteredConnections.isEmpty) {
            return _buildEmptyState();
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // --- New Matches Section ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Text(
                          "New Matches",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          itemCount: filteredConnections.length,
                          itemBuilder: (context, index) {
                            final friendId = filteredConnections[index]['friendId'];
                            return _buildNewMatchItem(context, friendId);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Messages Section ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: Text(
                    "Messages",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),

              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final friendId = filteredConnections[index]['friendId'];
                    return _buildChatItem(context, currentUid, friendId);
                  },
                  childCount: filteredConnections.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNewMatchItem(BuildContext context, String friendId) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(friendId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(width: 85);
        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final photo = data['profilePhoto'] ?? data['image'] ?? '';
        final name = data['name'] ?? '...';

        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peerId: friendId, peerName: name))),
          child: Container(
            width: 85,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFFD297B), Color(0xFFFF655B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white,
                    backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
                    child: photo.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name.split(' ')[0],
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatItem(BuildContext context, String currentUid, String friendId) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(friendId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final photo = data['profilePhoto'] ?? data['image'] ?? '';
        final name = data['name'] ?? 'Unknown';

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('chats')
              .doc(getChatId(currentUid, friendId))
              .collection('messages')
              .orderBy('timestamp', descending: true)
              .limit(1)
              .snapshots(),
          builder: (context, chatSnap) {
            String lastMsg = 'Tap to say hi! 👋';
            String time = '';
            bool hasUnread = false;

            if (chatSnap.hasData && chatSnap.data!.docs.isNotEmpty) {
              final msgData = chatSnap.data!.docs.first.data() as Map<String, dynamic>;
              lastMsg = msgData['message'] ?? '[Image]';
              hasUnread = msgData['receiverId'] == currentUid && !(msgData['seen'] ?? false);
              
              if (msgData['timestamp'] != null) {
                final date = (msgData['timestamp'] as Timestamp).toDate();
                time = "${date.hour}:${date.minute.toString().padLeft(2, '0')}";
              }
            }

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.grey.shade100,
                  backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
                  child: photo.isEmpty ? const Icon(Icons.person, color: Colors.grey) : null,
                ),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    time,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: hasUnread ? Theme.of(context).colorScheme.primary : Colors.grey.shade400,
                      fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  lastMsg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: hasUnread ? Colors.black87 : Colors.grey.shade600,
                    fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              trailing: hasUnread 
                ? Container(
                    width: 12, 
                    height: 12, 
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Color(0xFFFD297B), Color(0xFFFF655B)]),
                      shape: BoxShape.circle,
                    ),
                  )
                : const Icon(Icons.chevron_right, color: Colors.black12),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(peerId: friendId, peerName: name))),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset('assets/animations/Dating Scene.json', height: 280),
          const SizedBox(height: 20),
          Text(
            "No Messages Yet",
            style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "When you match with someone, your conversations will appear here.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  String getChatId(String userA, String userB) {
    final ids = [userA, userB];
    ids.sort();
    return ids.join('_');
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[50]!,
      child: ListView.builder(
        itemCount: 8,
        itemBuilder: (_, __) => ListTile(
          leading: const CircleAvatar(radius: 32),
          title: Container(height: 15, width: 100, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
          subtitle: Container(height: 12, width: 200, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
        ),
      ),
    );
  }
}