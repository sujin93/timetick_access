import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../overlay/FaceOverLay.dart';
import 'controller/attendance_controller.dart';

class AttendanceView extends StatelessWidget {
  AttendanceView({super.key});

  final AttendanceController controller = Get.put(AttendanceController());
  Rect scaleRect({
    required Rect rect,
    required Size imageSize,
    required Size screenSize,
  }) {
    final scaleX = screenSize.width / imageSize.height;
    final scaleY = screenSize.height / imageSize.width;

    final left = rect.left * scaleX;
    final top = rect.top * scaleY;
    final right = rect.right * scaleX;
    final bottom = rect.bottom * scaleY;

    return Rect.fromLTRB(left, top, right, bottom);
  }
  Rect mirrorRect(Rect rect, Size screenSize) {
    return Rect.fromLTWH(
      screenSize.width - rect.right,
      rect.top,
      rect.width,
      rect.height,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GetBuilder<AttendanceController>(
        builder: (v) {
          if (!v.isCameraReady) {
            return const Center(child: CircularProgressIndicator());
          }

          return Stack(
            children: [
              /// CAMERA
              Positioned.fill(child: CameraPreview(v.cameraController!)),

              /// OVERLAY
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.25)),
              ),


              if (v.lastFaceRect != null)
                Builder(
                  builder: (context) {
                    final previewSize = v.cameraController!.value.previewSize!;
                    final screenSize = MediaQuery.of(context).size;

                    // 1️⃣ scale MLKit rect to screen
                    Rect rect = scaleRect(
                      rect: v.lastFaceRect!,
                      imageSize: previewSize,
                      screenSize: screenSize,
                    );

                    // 2️⃣ mirror for front camera
                    rect = mirrorRect(rect, screenSize);

                    return FaceScannerOverlay(
                      rect: rect,
                      previewSize: previewSize,
                      meshPoints: v.lastFaceMeshPoints,
                    );
                  },
                ),




              /// TOP BAR (Optional)
              Positioned(
                top: 50,
                left: 16,
                child: Row(
                  children: const [
                    Icon(Icons.face, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      "Face Recognition",
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),

              /// STATUS PANEL
              Align(
                alignment: Alignment.bottomCenter,
                child: _statusPanel(v),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===========================
  // STATUS PANEL
  // ===========================
  Widget _statusPanel(AttendanceController v) {
    /// ===========================
    /// SCANNING MODE
    /// ===========================
    if (v.currentCandidate == null) {
      return _scanningUI();
    }

    final seconds = v.countdown;
    final progress = (5 - seconds) / 5;
    final isSuccess = seconds <= 1;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.9),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: isSuccess
                ? Colors.green.withOpacity(0.4)
                : Colors.blueAccent.withOpacity(0.3),
            blurRadius: 20,
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// PROGRESS BAR
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation(
                isSuccess ? Colors.green : Colors.blueAccent,
              ),
            ),
          ),

          const SizedBox(height: 18),

          /// FACE ICON + COUNTDOWN
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSuccess ? Colors.green : Colors.blueAccent,
              boxShadow: [
                BoxShadow(
                  color: (isSuccess ? Colors.green : Colors.blueAccent)
                      .withOpacity(0.5),
                  blurRadius: 20,
                )
              ],
            ),
            child: isSuccess
                ? const Icon(Icons.check, color: Colors.white, size: 30)
                : Text(
              seconds.toString(),
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// NAME
          Text(
            v.currentCandidate!.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 4),

          /// STATUS TEXT
          Text(
            isSuccess ? "Attendance marked ✅" : "Hold still...",
            style: TextStyle(
              color: isSuccess ? Colors.greenAccent : Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================
  // SCANNING UI
  // ===========================
  Widget _scanningUI() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, color: Colors.white70),
          SizedBox(width: 10),
          Text(
            "Scanning face...",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

