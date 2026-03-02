import 'package:facetick/core/sizedbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import '../../core/app_color.dart';
import '../attendance/attendance_history_view.dart';
import '../attendance/attendance_view.dart';
import '../register_face/register_face_view.dart';
import 'dashboard_button.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h),

        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  "Powered by TimeTick",
                  style: TextStyle(color: AppColor.colorBlack, fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),
      ),

      backgroundColor: const Color(0xFFF8F8FF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColor.colorBlack,
        elevation: 0,
        title: const Text(
          "Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          ClipPath(
            clipper: ModernDiagonalCurveClipper(),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.49,
              width: double.infinity,
              color: AppColor.colorBlack,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20.r),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 30.h),
              
                  Text(
                    "Hi 👋,",
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
              
                  SizedBox(height: 8.h),
              
                  Text(
                    "Choose an action to get started",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.25.h),
              
                  DashboardActionButton(
                    title: "Register Face",
                    subtitle: "Add a new face to the system",
                    icon: Icons.face_retouching_natural,
                    gradientColors: const [Color(0xFF6C63FF), Color(0xFF5A52D5)],
                    onTap: () {
                      Get.to(
                        () => RegisterFaceView(),
                        transition: Transition.zoom,
                        duration: const Duration(milliseconds: 300),
                      );
                    },
                  ),
              
                  SizedBox(height: 16.h),
              
                  DashboardActionButton(
                    title: "Attendance Capture",
                    subtitle: "Identify registered faces",
                    icon: Icons.camera_alt_rounded,
                    gradientColors: const [Color(0xFF00D4AA), Color(0xFF00B890)],
                    onTap: () {
                      Get.to(
                        () => AttendanceView(),
                        transition: Transition.zoom,
                        duration: const Duration(milliseconds: 300),
                      );
                    },
                  ),
              
                  kHeight10,
              
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.to(() => AttendanceHistoryView());
                      },
                      icon: const Icon(Icons.history),
                      label: const Text('Attendance History'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColor.colorBlack,
                        foregroundColor: Colors.white,
                        elevation: 6,
                        padding:  EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
              
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BlobClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.moveTo(0, size.height * 0.6);

    path.cubicTo(
      size.width * 0.2,
      size.height,
      size.width * 0.8,
      size.height * 0.3,
      size.width,
      size.height * 0.7,
    );

    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class ModernDiagonalCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.lineTo(0, size.height * 0.65);

    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.85,
      size.width,
      size.height * 0.55,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
