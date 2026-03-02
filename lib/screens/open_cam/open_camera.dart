import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controller/opencam_controller.dart';

class FaceCheckView extends GetView<OpenCamController> {
  const FaceCheckView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GetBuilder<OpenCamController>(
        builder: (v) {
          /// CAMERA LOADING
          if (!v.isCameraInitialized) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          return Stack(
            children: [
              /// CAMERA PREVIEW
              Positioned.fill(
                child: CameraPreview(v.cameraController!),
              ),

              /// FACE STATUS
              Positioned.fill(
                child: Center(child: _statusWidget(v)),
              ),

              /// CAPTURING OVERLAY
              if (v.isCapturing)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.75),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 12),
                          Text(
                            "Capturing...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// FACE STATUS UI
  Widget _statusWidget(OpenCamController v) {
    /// During capture → hide status
    if (v.isCapturing) return const SizedBox();

    /// No face
    if (!v.isFaceValid) {
      return const Text(
        "Align your face",
        style: TextStyle(color: Colors.red, fontSize: 18),
      );
    }

    /// Face detected
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        CircularProgressIndicator(color: Colors.green),
        SizedBox(height: 10),
        Text(
          "Hold still...",
          style: TextStyle(color: Colors.green, fontSize: 18),
        ),
      ],
    );
  }
}
