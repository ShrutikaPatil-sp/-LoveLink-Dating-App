import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:firebase_database/firebase_database.dart';

class DoodleController extends GetxController {
  RxInt timer = 0.obs;
  RxMap<String, String> drawings = <String, String>{}.obs;
  Rx<Room?> currentRoom = Rx<Room?>(null);

  final database = FirebaseDatabase.instanceFor(
    databaseURL: "https://login-5fae0-default-rtdb.asia-southeast1.firebasedatabase.app",
    app: Firebase.app(),
  ).ref();

  /// Create or join a room
  Future<bool> joinRoom(String roomId, String userId) async {
    final roomRef = database.child("rooms/$roomId");
    final snapshot = await roomRef.get();

    if (!snapshot.exists) return false;

    await roomRef.child("users/$userId").set(true);

    // Listen to room updates
    roomRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) currentRoom.value = Room.fromMap(data);
    });

    // Start timer when both users are in
    roomRef.child("users").onValue.listen((event) {
      final users = event.snapshot.value as Map?;
      if (users != null && users.length == 2 && timer.value == 0) {
        startTimer(roomId, 60);
      }
    });

    return true;
  }

  /// Create a new room
  Future<String> createRoom(String userId) async {
    final roomId = "room_${DateTime.now().millisecondsSinceEpoch}";
    final prompt = await _getRandomPrompt();

    await database.child("rooms/$roomId").set({
      'prompt': prompt,
      'timer': 60,
      'users': {userId: true},
      'drawings': {},
    });

    return roomId;
  }

  /// Create or join room
  Future<void> createOrJoinRoom(String roomId, String userId) async {
    final roomRef = database.child("rooms/$roomId");
    final snapshot = await roomRef.get();

    if (!snapshot.exists) {
      await createRoom(userId);
    } else {
      await joinRoom(roomId, userId);
    }
  }

  Future<String> _getRandomPrompt() async {
    final prompts = ["Draw a house", "Draw a cat", "Draw a car", "Draw a tree", "Draw a sun"];
    prompts.shuffle();
    return prompts.first;
  }

  void startTimer(String roomId, int seconds) {
    timer.value = seconds;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (timer.value > 0) {
        timer.value--;
        database.child("rooms/$roomId/timer").set(timer.value);
        return true;
      }
      return false;
    });
  }

  void submitDrawing(String roomId, String userId, String base64Img) {
    drawings[userId] = base64Img;
    database.child("rooms/$roomId/drawings/$userId").set(base64Img);
  }

  String? getOpponentId(String userId) {
    if (currentRoom.value?.drawings == null) return null;
    final keys = currentRoom.value!.drawings!.keys.where((k) => k != userId).toList();
    return keys.isNotEmpty ? keys.first : null;
  }
}

class Room {
  final String prompt;
  final int timer;
  final Map<String, String>? drawings;

  Room({required this.prompt, required this.timer, this.drawings});

  factory Room.fromMap(Map data) {
    return Room(
      prompt: data['prompt'] ?? "",
      timer: data['timer'] ?? 60,
      drawings: (data['drawings'] as Map?)?.map((key, value) => MapEntry(key.toString(), value.toString())),
    );
  }
}
