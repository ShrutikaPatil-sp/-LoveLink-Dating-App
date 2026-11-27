import 'dart:async';
import 'dart:ui' as ui;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import '../controller/doodle_controller.dart';

class DoodleGameScreen extends StatefulWidget {
  final String roomId;
  final String userId;
  final String opponentId;

  const DoodleGameScreen({super.key, required this.roomId, required this.userId, required this.opponentId});

  @override
  State<DoodleGameScreen> createState() => _DoodleGameScreenState();
}

class _DoodleGameScreenState extends State<DoodleGameScreen> {
  final DoodleController controller = Get.find();
  List<Offset> points = [];
  GlobalKey canvasKey = GlobalKey();
  ui.Image? opponentImage;

  String? opponentId;
  StreamSubscription<Room?>? _roomSub;

  @override
  void initState() {
    super.initState();

    // Listen to room changes
    _roomSub = controller.currentRoom.listen((room) {
      if (room != null) {
        opponentId ??= controller.getOpponentId(widget.userId);

        if (opponentId != null &&
            room.drawings != null &&
            room.drawings![opponentId!] != null) {
          _updateOpponentImage(room.drawings![opponentId!]!);
        }
      }
    });

    // Start timer if not started
    if (controller.timer.value == 0) controller.startTimer(widget.roomId, 60);
  }

  @override
  void dispose() {
    _roomSub?.cancel();
    super.dispose();
  }

  Future<void> _updateOpponentImage(String base64) async {
    try {
      final bytes = base64Decode(base64);
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        opponentImage = frame.image;
      });
    } catch (e) {
      debugPrint("Error decoding opponent image: $e");
    }
  }

  Future<void> submitDrawing() async {
    final boundary = canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;

    final pngBytes = byteData.buffer.asUint8List();
    final base64Img = base64Encode(pngBytes);

    controller.submitDrawing(widget.roomId, widget.userId, base64Img);
  }

  void clearCanvas() => setState(() => points.clear());

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final canvasWidth = media.size.width * 0.95;
    final canvasHeight = media.orientation == Orientation.portrait
        ? media.size.height * 0.6
        : media.size.height * 0.7;
    final strokeWidth = (media.size.width * 0.012).clamp(2.0, 8.0);

    return Scaffold(
      body: Obx(() {
        final room = controller.currentRoom.value;
        if (room == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text("Draw this:", style: TextStyle(fontSize: 20)),
              const SizedBox(height: 10),
              Text(room.prompt, style: TextStyle(fontSize: 25, color: Colors.amber)),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Container(
                            width: canvasWidth,
                            height: canvasHeight,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: RepaintBoundary(
                              key: canvasKey,
                              child: GestureDetector(
                                onPanUpdate: (details) {
                                  final renderBox = canvasKey.currentContext?.findRenderObject() as RenderBox?;
                                  if (renderBox == null) return;
                                  setState(() {
                                    points.add(renderBox.globalToLocal(details.globalPosition));
                                  });
                                },
                                onPanEnd: (_) => setState(() => points.add(Offset.zero)),
                                child: CustomPaint(
                                  painter: _DrawingPainter(points, strokeWidth, opponentImage),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Column(
                          children: [
                            FloatingActionButton(
                              heroTag: "clearBtn",
                              onPressed: clearCanvas,
                              backgroundColor: Colors.redAccent,
                              mini: true,
                              child: const Icon(Icons.clear),
                            ),
                            const SizedBox(height: 10),
                            FloatingActionButton(
                              heroTag: "doneBtn",
                              onPressed: submitDrawing,
                              backgroundColor: Colors.greenAccent,
                              mini: true,
                              child: const Icon(Icons.check),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Obx(() => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "⏳ ${controller.timer.value}s",
                            style: const TextStyle(color: Colors.white),
                          ),
                        )),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<Offset> points;
  final double strokeWidth;
  final ui.Image? opponentImage;

  _DrawingPainter(this.points, this.strokeWidth, this.opponentImage);

  @override
  void paint(Canvas canvas, Size size) {
    if (opponentImage != null) canvas.drawImage(opponentImage!, Offset.zero, Paint());

    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.zero && points[i + 1] != Offset.zero) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
