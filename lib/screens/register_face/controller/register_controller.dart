import 'dart:io';
import 'dart:math' hide log;
import 'dart:developer';
import 'package:facetick/modals/user_modal.dart';
import 'package:hive/hive.dart';
import 'package:image/image.dart' as img;
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';
import '../../../Services/face_embedding_service.dart';
import '../../../utils/app_toast.dart';

class RegisterFaceController extends GetxController {
  TextEditingController newEmpNameController = TextEditingController();
  TextEditingController newEmpIdController = TextEditingController();
  String? faceImagePath;
  File? pickedPath;
  List<double>? currentEmbedding;
  final FaceEmbeddingService embeddingService = FaceEmbeddingService();
  final ImagePicker picker = ImagePicker();

  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  void setFaceImage(String path, List<double> embedding) {
    faceImagePath = path;
    currentEmbedding = embedding;
    update();
  }

  List<double> createEmbedding(img.Image face) {
    //IOS
    /*final flipped = img.flipHorizontal(face);
    var emb = embeddingService.getEmbedding(flipped);*/
    img.Image processed;

    if (Platform.isAndroid) {
      processed = img.flipHorizontal(face);
    } else {
      processed = face; // iOS already correct
    }
    var emb = embeddingService.getEmbedding(processed);
    return normalize(emb);
  }

  Future<void> pickAndEmbedFace() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    pickedPath = File(picked.path);

    final faces = await faceDetector.processImage(
      InputImage.fromFile(pickedPath!),
    );

    if (faces.isEmpty) {
      AppToast.error("No face found");
      return;
    }

    if (faces.length > 1) {
      AppToast.error("Multiple faces detected");
      return;
    }

    final face = faces.first;

    final bytes = await pickedPath!.readAsBytes();

    final img.Image fullImage = img.decodeImage(bytes)!;

    final cropped = cropFace(fullImage, face.boundingBox);

    final embedding = createEmbedding(cropped);

    faceImagePath = pickedPath!.path;

    currentEmbedding = embedding;

    update();

    AppToast.success("Face ready for enrollment");
  }

  img.Image cropFace(img.Image image, Rect rect) {
    final x = max(0, rect.left.toInt());
    final y = max(0, rect.top.toInt());
    final w = min(rect.width.toInt(), image.width - x);
    final h = min(rect.height.toInt(), image.height - y);

    return img.copyCrop(image, x: x, y: y, width: w, height: h);
  }

  // Normalize embedding
  List<double> normalize(List<double> emb) {
    double sum = 0;
    for (var e in emb) {
      sum += e * e;
    }
    final mag = sqrt(sum);
    return emb.map((e) => e / mag).toList();
  }

  //store enroll user data live and pick : ---  use hive //sujin

  Future<void> enrollEmployee() async {
    if (currentEmbedding == null || faceImagePath == null) {
      AppToast.error("Capture or pick face first");
      return;
    }

    final id = newEmpIdController.text.trim();
    final name = newEmpNameController.text.trim();

    if (id.isEmpty || name.isEmpty) {
      AppToast.error("Enter name and ID");
      return;
    }

    final box = Hive.box('employees');

    if (box.containsKey(id)) {
      AppToast.error("Employee ID already exists");
      return;
    }

    final user = UserModel(
      name: name,
      userId: id,
      imagePath: faceImagePath!,
      embedding: currentEmbedding!,
    );

    await box.put(id, user.toJson());

    AppToast.success("Employee enrolled successfully");

    clearForm();
    Get.back();
  }

  void clearForm() {
    newEmpNameController.clear();
    newEmpIdController.clear();
    faceImagePath = null;
    currentEmbedding = null;
    update();
  }

  List<UserModel> getUsers = [];
  bool loadUsersOnReady = false;

  List<UserModel> getAllUsers() {
    final box = Hive.box('employees');

    getUsers = box.values.map((e) {
      final user = UserModel.fromJson(Map<String, dynamic>.from(e));
      debugPrint("User: ${user.name} (${user.userId})");
      log(user.embedding.toString());
      log(user.toJson().toString());
      return user;
    }).toList();

    //update();
    return getUsers;
  }

  Future<void> deleteEmployee(String id) async {
    final box = Hive.box('employees');

    if (!box.containsKey(id)) {
      AppToast.error("Employee not found");
      return;
    }

    await box.delete(id);
    AppToast.success("Employee deleted");
    update();
  }

  @override
  void onInit() {
    super.onInit();
    embeddingService.loadModel();
  }
}
