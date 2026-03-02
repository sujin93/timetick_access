import 'dart:ui';
import 'package:facetick/modals/user_modal.dart';
import 'package:flutter/cupertino.dart';
import 'package:image/image.dart' as img;
import 'package:camera/camera.dart';
import 'package:facetick/Services/face_embedding_service.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'dart:io';
import 'dart:math' hide log;
import 'dart:developer';
import 'package:hive/hive.dart';
import '../../../Services/location_service.dart';
import '../../../modals/punch_modal.dart';
import 'package:get/get.dart';


class AttendanceController extends  GetxController  with WidgetsBindingObserver {
  CameraController? cameraController;
  bool isCameraReady = false;
  bool isProcessing = false;

  final FaceEmbeddingService embeddingService = FaceEmbeddingService();

  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate,enableContours: true),
  );

  // ===============================
  // MATCH HOLD SYSTEM
  // ===============================
  DateTime? faceDetectedAt;
  UserModel? currentCandidate;
  int countdown = 5;
  static const holdDurationMs = 5000;

  // ===============================
  // STABILITY BUFFER
  // ===============================
  final List<List<double>> frameBuffer = [];
  static const int bufferSize = 5;

  // ===============================
  // CAMERA INIT
  // ===============================
  Future<void> initCam() async {
    final cameras = await availableCameras();
    if (kDebugMode) {
      print("printCameE${cameras.length}");
    }
    final front = cameras.firstWhere((e) => e.lensDirection == CameraLensDirection.front,);

    cameraController = CameraController(front,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await cameraController!.initialize();

    isCameraReady = true;
    update();

    startRecognition();
  }

  // ===============================
  // START STREAM
  // ===============================
  Rect? lastFaceRect;

  List<Point<int>>? lastFaceMeshPoints;

  void startRecognition() {
    cameraController!.startImageStream((image) async {
      if (isProcessing) return;
      isProcessing = true;

      try {
        final inputImage = convertToInputImage(image);
        final faces = await faceDetector.processImage(inputImage);
          var face = faces.first;

        if (faces.length == 1) {
          lastFaceRect = faces.first.boundingBox;
          final contour = face.contours[FaceContourType.face];

          if (contour != null) {
            lastFaceMeshPoints = contour.points;
          }
          await recognizeFace(image, faces.first);
        } else {
          resetHold();
          frameBuffer.clear();
        }

        updateCountdown();
        if (currentCandidate != null) update();
      } catch (e) {
        if (kDebugMode) print(e);
      }

      isProcessing = false;
    });
  }

  // ===============================
  // CORE RECOGNITION
  // ===============================


  Future<void> recognizeFace(CameraImage image, Face face) async {
    final imgImage = convertCameraImage(image);

    final rect = face.boundingBox;
    final cropped = img.copyCrop(
      imgImage,
      x: rect.left.toInt(),
      y: rect.top.toInt(),
      width: rect.width.toInt(),
      height: rect.height.toInt(),
    );
    img.Image processed = Platform.isAndroid
        ? img.flipHorizontal(cropped)
        : cropped;
    // SAME PIPELINE AS REGISTER
    //hide the next 3 line to IOS
    // final flipped = img.flipHorizontal(cropped);
    // var embedding = embeddingService.getEmbedding(flipped);
    // embedding = normalize(embedding);

    var embedding = embeddingService.getEmbedding(processed);
    embedding = normalize(embedding);

    // BUFFER
    frameBuffer.add(embedding);
    if (frameBuffer.length < bufferSize) return;
    if (frameBuffer.length > bufferSize) frameBuffer.removeAt(0);

    final avgEmbedding = averageEmbeddings(frameBuffer);

    final empBox = Hive.box('employees');

    UserModel? bestUser;
    double bestScore = -1;
    double secondBest = -1;

    for (var e in empBox.values) {
      final user = UserModel.fromJson(Map<String, dynamic>.from(e));

      final score = cosineSimilarity(avgEmbedding, user.embedding);

      // 🔥 DEBUG LOGS
      log("------ ${user.name} ------");
      log("Similarity: $score");

      if (kDebugMode) {
        print("${user.name} similarity: $score");
      }

      if (score > bestScore) {
        secondBest = bestScore;
        bestScore = score;
        bestUser = user;
      } else if (score > secondBest) {
        secondBest = score;
      }
    }

    final margin = bestScore - secondBest;

    log("BEST MATCH: ${bestUser?.name}");
    log("BEST SCORE: $bestScore");
    log("MARGIN: $margin");

    if (bestUser != null && bestScore > 0.65 && margin > 0.08) {
      await handleMatch(bestUser);
    } else {
      resetHold();
    }
  }

  // ===============================
  // MATCH HOLD LOGIC
  // ===============================
  Future<void> handleMatch(UserModel user) async {
    if (currentCandidate?.userId != user.userId) {
      currentCandidate = user;
      faceDetectedAt = DateTime.now();
      update();
      return;
    }

    final holdMs = DateTime.now().difference(faceDetectedAt!).inMilliseconds;
    if (holdMs < holdDurationMs) return;

    currentCandidate = null;
    faceDetectedAt = null;
    countdown = holdDurationMs ~/ 1000;
    update();

    //await markAttendance(user);
  }

  // ===============================
  // ATTENDANCE SAVE
  // ===============================
/*  Future<void> markAttendance(UserModel user) async {
    final type = getNextPunchType(user.userId);
    final position = await LocationService.getCurrentLocation();

    final punch = PunchModel(
      userId: user.userId,
      name: user.name,
      time: DateTime.now(),
      latitude: position?.latitude ?? 0,
      longitude: position?.longitude ?? 0,
      type: type,
    );

    final box = Hive.box('attendance');
    await box.add(punch.toJson());

    Get.snackbar(
      type == PunchType.checkIn
          ? "Welcome ${user.name}"
          : "Goodbye ${user.name}",
      type == PunchType.checkIn ? "Checked In ✅" : "Checked Out 👋",
      duration: const Duration(seconds: 2),
    );
  }*/

  // ===============================
  // HELPERS
  // ===============================
  List<double> normalize(List<double> emb) {
    double sum = 0;
    for (var e in emb) sum += e * e;
    final mag = sqrt(sum);
    return emb.map((e) => e / mag).toList();
  }

  List<double> averageEmbeddings(List<List<double>> list) {
    final avg = List.filled(list[0].length, 0.0);

    for (var emb in list) {
      for (int i = 0; i < emb.length; i++) {
        avg[i] += emb[i];
      }
    }

    for (int i = 0; i < avg.length; i++) {
      avg[i] /= list.length;
    }

    return normalize(avg);
  }

  double cosineSimilarity(List<double> a, List<double> b) {
    double dot = 0;
    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
    }
    return dot;
  }

  void resetHold() {
    currentCandidate = null;
    faceDetectedAt = null;
    countdown = 5;
    update();
  }

  void updateCountdown() {
    if (faceDetectedAt == null) {
      countdown = holdDurationMs ~/ 1000;
      return;
    }

    final diff = DateTime.now().difference(faceDetectedAt!).inMilliseconds;
    final remaining = (holdDurationMs - diff) / 1000;
    countdown = remaining.ceil().clamp(0, holdDurationMs ~/ 1000);
  }

  // ===============================
  // PUNCH TYPE
  // ===============================
  PunchType getNextPunchType(String userId) {
    final box = Hive.box('attendance');
    final today = DateTime.now();

    final punches = box.values
        .map((e) => PunchModel.fromJson(Map<String, dynamic>.from(e)))
        .where((p) =>
    p.userId == userId &&
        p.time.year == today.year &&
        p.time.month == today.month &&
        p.time.day == today.day)
        .toList()
      ..sort((a, b) => a.time.compareTo(b.time));

    if (punches.isEmpty) return PunchType.checkIn;
    return punches.last.type == PunchType.checkIn
        ? PunchType.checkOut
        : PunchType.checkIn;
  }

  // ===============================
  // LIFECYCLE
  // ===============================
  @override
  void onInit() async {
    WidgetsBinding.instance.addObserver(this);
    print(!embeddingService.isLoaded);
    if (!embeddingService.isLoaded) {
      await embeddingService.loadModel();
    }
    initCam();
    super.onInit();
  }

  @override
  void onClose() async {
    try {
      if (cameraController != null) {
        if (cameraController!.value.isStreamingImages) {
          cameraController!.stopImageStream();
        }
        if (cameraController!.value.isInitialized) {
          await cameraController!.dispose();
        }
      }
      await faceDetector.close();
    } catch (_) {}
    super.onClose();
  }

  // ===============================
  // IMAGE CONVERSION
  // ===============================
  InputImage convertToInputImage(CameraImage image) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }

    final bytes = allBytes.done().buffer.asUint8List();

    //add the rotation in reuse in IOS
    final rotation = Platform.isIOS
        ? InputImageRotation.rotation0deg
        : InputImageRotation.rotation270deg;
    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
     //   rotation: InputImageRotation.rotation270deg,
        rotation: rotation,
        format: Platform.isAndroid
            ? InputImageFormat.nv21
            : InputImageFormat.bgra8888,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  img.Image convertCameraImage(CameraImage image) {

    //this logic add to IOS

  //  ------
    if (Platform.isIOS) {
      final plane = image.planes.first;
      return img.Image.fromBytes(
        width: image.width,
        height: image.height,
        bytes: plane.bytes.buffer,
        order: img.ChannelOrder.bgra,
      );
    }//------
    final width = image.width;
    final height = image.height;
    final imgImage = img.Image(width: width, height: height);

    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final uvRowStride = uPlane.bytesPerRow;
    final uvPixelStride = uPlane.bytesPerPixel ?? 1;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final yVal = yPlane.bytes[y * yPlane.bytesPerRow + x];
        final uvIndex = (y ~/ 2) * uvRowStride + (x ~/ 2) * uvPixelStride;
        final uVal = uPlane.bytes[uvIndex];
        final vVal = vPlane.bytes[uvIndex];

        final r = (yVal + 1.402 * (vVal - 128)).clamp(0, 255).toInt();
        final g = (yVal - 0.344 * (uVal - 128) - 0.714 * (vVal - 128))
            .clamp(0, 255)
            .toInt();
        final b = (yVal + 1.772 * (uVal - 128)).clamp(0, 255).toInt();

        imgImage.setPixelRgb(x, y, r, g, b);
      }
    }

    // 🔥 CRITICAL FIX
    return img.copyRotate(imgImage, angle: 270);
  }

}

