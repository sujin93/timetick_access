import 'dart:io';

import 'package:facetick/binding/face_binding.dart';
import 'package:facetick/core/sizedbox.dart';
import 'package:facetick/screens/register_face/controller/register_controller.dart';
import 'package:facetick/screens/open_cam/open_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'all_users.dart';

class RegisterFaceView extends StatelessWidget {
  RegisterFaceView({super.key});

  final RegisterFaceController controller = Get.put(RegisterFaceController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          "Access Enrollment",
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600),
        ),
        elevation: 1,
        backgroundColor: const Color.fromARGB(255, 124, 43, 59),
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back_ios_new_outlined, color: Colors.white),
        ),
        actions: [
          TextButton(
            style: ButtonStyle(
              splashFactory: NoSplash.splashFactory,
              overlayColor: MaterialStateProperty.all(Colors.transparent),
            ),
            onPressed: () {
              /*controller.loadUsersOnReady = true;*/
              print(controller.loadUsersOnReady);
              Get.to(() => AllUsersView());
            },
            child: Text(
              "All Users",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enroll Your Identity",
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Please provide your details and capture your face photo",
                style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
              ),

              SizedBox(height: 32.h),

              Text(
                "User Information",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),

              SizedBox(height: 16.h),

              GetBuilder<RegisterFaceController>(
                builder: (data) {
                  return TextField(
                    controller: data.newEmpNameController,
                    decoration: appInputDecoration(
                      label: "Name",
                      prefixIcon: Icons.person_outline,
                    ),
                  );
                },
              ),

              kHeight15,

              GetBuilder<RegisterFaceController>(
                builder: (data) {
                  return TextField(
                    controller: data.newEmpIdController,
                    decoration: appInputDecoration(
                      label: "Employee Id",
                      prefixIcon: Icons.badge_outlined,
                    ),
                  );
                },
              ),

              kHeight30,

              Text(
                "Face Capture",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),

              SizedBox(height: 16.h),

              GetBuilder<RegisterFaceController>(
                builder: (v) {
                  return Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            //      v.captureLiveFace();
                            final result = await Get.to(() => FaceCheckView(), binding: FaceBinding(),);
                            /*  if (result != null) {
                              controller.setFaceImage(
                                result["path"],
                                result["embedding"],
                              );
                            }*/
                            if (result is Map) {
                              result.forEach((key, value) {
                                debugPrint("----------------->$key : $value");
                              });
                            }

                            if (result is Map) {
                              controller.setFaceImage(
                                result["path"],
                                List<double>.from(result["embedding"]),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            height: MediaQuery.of(context).size.height * 0.08,
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 124, 43, 59),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 28.sp,
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  "Take Photo",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: 16.w),

                      Expanded(
                        child: InkWell(
                          onTap: () {
                            controller.pickAndEmbedFace();
                          },
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            height: MediaQuery.of(context).size.height * 0.08,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: const Color.fromARGB(255, 124, 43, 59),
                                width: 0.9,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.photo_library,
                                  color: const Color.fromARGB(255, 124, 43, 59),
                                  size: 28.sp,
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  "Initiate Face Scan",
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      124,
                                      43,
                                      59,
                                    ),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              SizedBox(height: 12.h),

              Text(
                "Make sure your face is clearly visible in good lighting",
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              ),

              SizedBox(height: 20.h),

              GetBuilder<RegisterFaceController>(
                builder: (v) {
                  if (v.faceImagePath == null) {
                    return const SizedBox();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Captured Face",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Image.file(
                          File(v.faceImagePath!),
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  );
                },
              ),

              SizedBox(height: 20.h),

              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: () {
                    controller.enrollEmployee();
                    // print('Enroll datz ${}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 124, 43, 59),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    "Enroll In",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration appInputDecoration({
  required String label,
  IconData? prefixIcon,
  Widget? suffixIcon,
}) {
  const primaryColor = Color.fromARGB(255, 124, 43, 59);

  return InputDecoration(
    labelText: label,

    labelStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),

    prefixIcon: prefixIcon != null
        ? Icon(prefixIcon, color: primaryColor, size: 20.sp)
        : null,

    suffixIcon: suffixIcon,

    filled: true,
    fillColor: Colors.grey.shade50,

    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1.w),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: primaryColor, width: 1.0.w),
    ),

    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.red, width: 1.0.w),
    ),

    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: Colors.red, width: 1.5.w),
    ),
  );
}
