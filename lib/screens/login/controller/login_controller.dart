import 'dart:convert';
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/api.dart';
import '../../../modals/login_modal.dart';
import '../../../utils/app_toast.dart';
import '../../DashBoard/dashboard_view.dart';
import '../login_view.dart';

class LoginController extends GetxController {
  TextEditingController usernameController = TextEditingController(
    text: 'CR14569',
  );
  TextEditingController passwordController = TextEditingController(
    text: 'admin123',
  );

  bool isPasswordHidden = true;
  bool isLoading = false;
  LoginModal ? loginModal;


  void togglePassword() {
    isPasswordHidden = !isPasswordHidden;
    update();
  }

  Future<void>logiApi()async{
    try{
      String username = usernameController.text.trim();
      String password = passwordController.text.trim();

      if (username.isEmpty || password.isEmpty) {
        AppToast.error("Username and Password required");
        return;
      }

      isLoading = true;
      update();

      var response = await http.post(
        Uri.parse(URL.loginURL),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({"UserName": username, "password": password}),
      );

      if(response.statusCode ==200 ){
        var data = jsonDecode(response.body);
        loginModal = LoginModal.fromJson(data);
        if (kDebugMode) {
          log(loginModal.toString());
        }
        if(loginModal!.success == true){
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("isLoggedIn", true);
          Get.offAll(() => const DashboardScreen());
        }else{
          AppToast.error(loginModal?.message ?? "Login failed");
        }
      }



    }catch(e){
      isLoading = false;
      update();
      AppToast.error("Network Error");
    }
    isLoading =false;update();
  }
  Future<void> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool("isLoggedIn") ?? false;

    await Future.delayed(const Duration(seconds: 2));

    if (isLoggedIn) {
      Get.offAll(() => const DashboardScreen());
    } else {
      Get.offAll(() =>  LoginView());
    }
  }


  Future<void> login() async {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      AppToast.error("Username and Password required");
      return;
    }

   // if (kDebugMode) {

      await Future.delayed(const Duration(seconds: 1));

      isLoading = false;
      update();

      AppToast.success("Login Successful");

      // Navigate
      // Get.off(() => LiveFaceAutoPage());
       Get.to(() => DashboardScreen());
      return;
  //  }

    /*try {
      isLoading = true;
      update();

      var response = await http.post(
        Uri.parse(URL.loginURL),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"UserName": username, "password": password}),
      );

      isLoading = false;
      update();

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data != null) {
          AppToast.success("Login Successful");
          // Get.off(() => LiveFaceAutoPage());
        } else {
          AppToast.error("Invalid Credentials", position: ToastPosition.center);
        }
      } else {
        AppToast.error("Server Error ${response.statusCode}");
      }
    } catch (e) {
      isLoading = false;
      update();
      AppToast.error("Network Error");
    }*/
  }
}
