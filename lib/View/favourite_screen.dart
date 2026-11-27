import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/View/chatscreen.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

class FavouriteScreen extends StatefulWidget {
  const FavouriteScreen({super.key, required List<Map<String, dynamic>> likedProfiles});

  @override
  State<FavouriteScreen> createState() => _FavouriteScreenState();
}

class _FavouriteScreenState extends State<FavouriteScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? myProfilePhoto;

  @override
  void initState() {
    super.initState();
    _fetchMyProfilePhoto();
  }

  Future<void> _fetchMyProfilePhoto() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final doc = await _firestore.collection('users').doc(currentUser.uid).get();
    if (doc.exists) {
      setState(() {
        myProfilePhoto = doc.data()?['profilePhoto'] ?? doc.data()?['image'];
      });
    }
  }

  Future<void> _acceptConnection(String likedUserId, String name, String photo) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    // Show Match Animation/Dialog
    _showMatchDialog(likedUserId, name, photo);

    // Update Firestore logic
    final batch = _firestore.batch();
    
    final userRef = _firestore.collection('users').doc(currentUser.uid).collection('connections').doc(likedUserId);
    final friendRef = _firestore.collection('users').doc(likedUserId).collection('connections').doc(currentUser.uid);

    batch.set(userRef, {'friendId': likedUserId, 'status': 'accepted', 'timestamp': FieldValue.serverTimestamp()});
    batch.set(friendRef, {'friendId': currentUser.uid, 'status': 'accepted', 'timestamp': FieldValue.serverTimestamp()});
    
    // Create Chat
    final chatId = _chatId(currentUser.uid, likedUserId);
    batch.set(_firestore.collection('chats').doc(chatId), {
      'userA': currentUser.uid,
      'userB': likedUserId,
      'lastMessage': 'You matched! Say hi 👋',
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  String _chatId(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }

  void _showMatchDialog(String peerId, String name, String photo) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          height: 400,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            image: const DecorationImage(image: AssetImage("assets/images/background.png"), fit: BoxFit.cover),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("It's a Match!", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _avatar(myProfilePhoto),
                  const SizedBox(width: 12),
                  _avatar(photo),
                ],
              ),
              const SizedBox(height: 40),
              Text("You and $name liked each other.", style: GoogleFonts.inter(color: Colors.white70)),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.pink, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(peerId: peerId, peerName: name),
                    ),
                  );
                },
                child: const Text("SEND A MESSAGE"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _avatar(String? url) {
    final hasUrl = url != null && url.isNotEmpty;
    return Container(
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
      child: CircleAvatar(
        radius: 50,
        backgroundImage: hasUrl ? NetworkImage(url) : null,
        backgroundColor: Colors.grey.shade200,
        child: hasUrl ? null : const Icon(Icons.person, size: 40, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return const Scaffold();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Likes You", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(onPressed: () {}, child: Text("Filter", style: GoogleFonts.inter(color: Colors.orange, fontWeight: FontWeight.bold))),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('users').doc(currentUser.uid).collection('likedBy').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return _buildEmptyState();

          final docs = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final name = data['name'] ?? 'Unknown';
              final photo = (data['profilePhoto'] ?? '').toString();
              final age = data['age'] ?? '';

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.grey.shade300,
                  image: photo.isNotEmpty
                      ? DecorationImage(image: NetworkImage(photo), fit: BoxFit.cover)
                      : null,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("$name, $age", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  onPressed: () => _acceptConnection(docs[index].id, name, photo),
                                  child: const Text("Match"),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => docs[index].reference.delete(),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset("assets/animations/Love is blind.json", height: 250),
          const SizedBox(height: 20),
          Text("No likes yet", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          Text("Keep swiping to get discovered!", style: GoogleFonts.inter(color: Colors.grey)),
        ],
      ),
    );
  }
}