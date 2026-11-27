import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:loginpagefordatingapp/Model/doodle_room_model.dart';

class DoodleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Listen to live updates of the room
  Stream<DoodleRoom> listenToRoom(String roomId) {
    return _firestore.collection("doodleRooms").doc(roomId).snapshots().map(
      (snapshot) => DoodleRoom.fromMap(snapshot.data()!),
    );
  }

  /// Create a new doodle room
  Future<void> createRoom(DoodleRoom room) async {
    await _firestore.collection("doodleRooms").doc(room.roomId).set(room.toMap());
  }

  /// Submit drawing of a user (stores base64 image)
  Future<void> submitDrawing({
    required String roomId,
    required String userId,
    required String imgBase64,
  }) async {
    final doc = await _firestore.collection("doodleRooms").doc(roomId).get();
    final room = DoodleRoom.fromMap(doc.data()!);

    await _firestore.collection("doodleRooms").doc(roomId).update({
      userId == room.player1Id ? "player1Drawing" : "player2Drawing": imgBase64,
    });
  }

  /// Start timer in Firestore
  Future<void> startTimer(String roomId) async {
    await _firestore.collection("doodleRooms").doc(roomId).update({
      "timerStarted": true,
    });
  }

  /// Mark match as finished
  Future<void> markCompleted(String roomId) async {
    await _firestore.collection("doodleRooms").doc(roomId).update({
      "isCompleted": true,
    });
  }
}
