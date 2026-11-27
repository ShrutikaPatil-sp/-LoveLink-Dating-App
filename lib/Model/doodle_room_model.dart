class DoodleRoom {
  final String roomId;
  final String player1Id;
  final String player2Id;
  final String prompt;
  final String? player1Drawing;
  final String? player2Drawing;
  final bool timerStarted;
  final bool isCompleted;

  DoodleRoom({
    required this.roomId,
    required this.player1Id,
    required this.player2Id,
    required this.prompt,
    this.player1Drawing,
    this.player2Drawing,
    this.timerStarted = false,
    this.isCompleted = false,
  });

  factory DoodleRoom.fromMap(Map<String, dynamic> json) {
    return DoodleRoom(
      roomId: json["roomId"],
      player1Id: json["player1Id"],
      player2Id: json["player2Id"],
      prompt: json["prompt"],
      player1Drawing: json["player1Drawing"],
      player2Drawing: json["player2Drawing"],
      timerStarted: json["timerStarted"] ?? false,
      isCompleted: json["isCompleted"] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "roomId": roomId,
      "player1Id": player1Id,
      "player2Id": player2Id,
      "prompt": prompt,
      "player1Drawing": player1Drawing,
      "player2Drawing": player2Drawing,
      "timerStarted": timerStarted,
      "isCompleted": isCompleted,
    };
  }
}
