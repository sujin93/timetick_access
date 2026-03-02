import 'dart:io';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../../../Services/face_embedding_service.dart';
import '../../../utils/app_toast.dart';

class OpenCamController extends GetxController with WidgetsBindingObserver {
  CameraController? cameraController;
  bool isCameraInitialized = false;
  bool isProcessing = false;
  bool isCapturing = false;
  bool isFaceValid = false;

  Rect? lastFaceRect;
  DateTime? faceDetectedTime;
  bool toastShown = false;

  final FaceEmbeddingService embeddingService = FaceEmbeddingService();

  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableLandmarks: true,
      enableTracking: true,
    ),
  );


  Future<void> initCamera() async {
    final cameras = await availableCameras();
    final front = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
    );

    cameraController = CameraController(
      front,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await cameraController!.initialize();
    isCameraInitialized = true;
    update();

    startImageStream();
  }

  // ===============================
  // STREAM FRAMES
  // ===============================
  void startImageStream() {
    cameraController!.startImageStream((CameraImage image) async {
      if (isProcessing || isCapturing) return;
      isProcessing = true;

      try {
        final inputImage = convertToInputImage(image);
        final faces = await faceDetector.processImage(inputImage);

        if (faces.length == 1) {
          final face = faces.first;
          lastFaceRect = face.boundingBox;

          if (validateFace(face)) {
            faceDetectedTime ??= DateTime.now();

            if (!toastShown) {
              toastShown = true;
              AppToast.success("Hold still...");
            }

            isFaceValid = true;
            update();

            final holdMs = DateTime.now().difference(faceDetectedTime!).inMilliseconds;

            if (holdMs > 600 && !isCapturing) {
              isCapturing = true;
              await captureValidFace();
              return;
            }
          } else {
            resetFaceState();
          }
        } else {
          resetFaceState();
        }
      } catch (_) {
        resetFaceState();
      }

      isProcessing = false;
      update();
    });
  }

  // ===============================
  // FACE QUALITY FILTER
  // ===============================
  bool validateFace(Face face) {
    final rect = face.boundingBox;

    if (rect.width < 80 || rect.height < 80) return false;
    if ((face.headEulerAngleY ?? 0).abs() > 8) return false;
    if ((face.headEulerAngleX ?? 0).abs() > 8) return false;

    final leftEye = face.leftEyeOpenProbability ?? 0.5;
    final rightEye = face.rightEyeOpenProbability ?? 0.5;

    if (leftEye < 0.4 || rightEye < 0.4) return false;

    return true;
  }

  void resetFaceState() {
    faceDetectedTime = null;
    toastShown = false;
    isFaceValid = false;
  }

  // ===============================
  // CAPTURE FINAL FACE
  // ===============================
  Future<void> captureValidFace() async {
    try {
      if (!isFaceValid || lastFaceRect == null) return;

      await cameraController!.stopImageStream();

      final file = await cameraController!.takePicture();
      final imageFile = File(file.path);

      final bytes = await imageFile.readAsBytes();
      final img.Image fullImage = img.decodeImage(bytes)!;

      final faceImage = cropFace(fullImage, lastFaceRect!);
      final embedding = createEmbedding(faceImage);

      isCapturing = false;
      isProcessing = false;
      update();

      await Future.delayed(const Duration(milliseconds: 50));

      Get.back(
        result: {
          "path": imageFile.path,
          "embedding": embedding,
        },
        closeOverlays: true,
      );
    } catch (e) {
      debugPrint("Capture error: $e");
    }
  }

  // ===============================
  // SHARED EMBEDDING PIPELINE
  // ===============================
  img.Image ?processedFace;
  List<double> createEmbedding(img.Image face) {

    // IOS
    /*final flipped = img.flipHorizontal(face);*/
    if (Platform.isAndroid) {
      processedFace = img.flipHorizontal(face);
    } else {
      processedFace = face;
    }

    final emb = embeddingService.getEmbedding(processedFace!);
    return normalize(emb);
  }

  // ===============================
  // SAFE FACE CROP
  // ===============================
  img.Image cropFace(img.Image image, Rect rect) {
    final x = max(0, rect.left.toInt());
    final y = max(0, rect.top.toInt());
    final w = min(rect.width.toInt(), image.width - x);
    final h = min(rect.height.toInt(), image.height - y);

    return img.copyCrop(image, x: x, y: y, width: w, height: h);
  }

  // ===============================
  // NORMALIZE
  // ===============================
  List<double> normalize(List<double> emb) {
    double sum = 0;
    for (var e in emb) {
      sum += e * e;
    }
    final mag = sqrt(sum);
    return emb.map((e) => e / mag).toList();
  }

  // ===============================
  // INPUT IMAGE CONVERTER
  // ===============================
  InputImage convertToInputImage(CameraImage image) {
    final buffer = WriteBuffer();
    for (final plane in image.planes) {
      buffer.putUint8List(plane.bytes);
    }

    final bytes = buffer.done().buffer.asUint8List();

    InputImageRotation rotation;

    if (Platform.isIOS) {
      rotation = InputImageRotation.rotation0deg;
    } else {
      rotation = InputImageRotationValue.fromRawValue(
        cameraController!.description.sensorOrientation,
      ) ??
          InputImageRotation.rotation0deg;
    }
   //this code is update to IOS
 /*   final rotation = InputImageRotationValue.fromRawValue(
      cameraController!.description.sensorOrientation,
    ) ??
        InputImageRotation.rotation0deg;*/

    final format = Platform.isAndroid
        ? InputImageFormat.nv21
        : InputImageFormat.bgra8888;

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  // ===============================
  // LIFECYCLE
  // ===============================
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    embeddingService.loadModel();
    initCamera();
  }

  @override
  void onClose() async {
    try {
      if (cameraController?.value.isStreamingImages == true) {
        await cameraController?.stopImageStream();
        //add the line IOS
        await Future.delayed(const Duration(milliseconds: 100));
      }
      await cameraController?.dispose();
      await faceDetector.close();
    } catch (_) {}
    super.onClose();
  }
}

