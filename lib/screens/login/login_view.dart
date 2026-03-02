import 'package:facetick/core/sizedbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/app_color.dart';
import 'controller/login_controller.dart';

class LoginView extends StatelessWidget {
  LoginView({super.key});

  final LoginController controller = Get.find<LoginController>();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: GetBuilder<LoginController>(
        builder: (controller) {
          return Stack(
            children: [
              ClipPath(
                clipper: DiagonalClipper(),
                child: Container(
                  height: size.height * 0.50,
                  width: double.infinity,
                  color: AppColor.colorBlack,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: size.height * 0.05),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: .center,
                            children: [
                              Text(
                                "TimeTick",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              kWidth5,
                              Container(
                                padding: EdgeInsets.all(1.r),
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                ),
                                child: ShaderMask(
                                  shaderCallback: (bounds) => const LinearGradient(
                                    colors: [

                                      Color(0xFFEB5757),
                                      Color(0xFF8D6E63),
                                    ],
                                  ).createShader(bounds),
                                  child: Text(
                                    "Access",
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white, // required
                                    ),
                                  ),
                                )

                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            "Powered by TimeTick",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.03,
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: size.height * 0.45),

                        const Text(
                          "Welcome Back",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: size.height * 0.04),

                        TextField(
                          controller: controller.usernameController,
                          decoration: decoration("Username"),
                        ),

                        SizedBox(height: size.height * 0.03),

                        TextField(
                          controller: controller.passwordController,
                          obscureText: controller.isPasswordHidden,
                          decoration: decoration(
                            "Password",
                            suffixIcon: IconButton(
                              icon: Icon(
                                controller.isPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: controller.togglePassword,
                            ),
                          ),
                        ),

                        SizedBox(height: size.height * 0.04),

                        SizedBox(
                          width: double.infinity,
                          height: size.height * 0.060,
                          child: GetBuilder<LoginController>(builder: (v){
                            return ElevatedButton(
                              onPressed: controller.isLoading
                                  ? null
                                  : controller.logiApi,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.colorBlack,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                              ),
                              child: controller.isLoading
                                  ?  SizedBox(
                                height: 20.h,
                                width: 20.w,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Text(
                                "Log In",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }),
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
}

InputDecoration decoration(String label, {Widget? suffixIcon}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(fontSize: 14, color: Colors.grey),

    filled: true,
    fillColor: Colors.white,

    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),

    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),

    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),

    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColor.idealColor, width: 1.5),
    ),

    suffixIcon: suffixIcon,
  );
}

class DiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    path.lineTo(0, size.height - 60);
    path.lineTo(size.width, size.height - 120);
    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
