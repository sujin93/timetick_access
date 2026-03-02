import 'package:get/get.dart';

import '../screens/open_cam/controller/opencam_controller.dart';


class FaceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OpenCamController>(() => OpenCamController());
  }
}
