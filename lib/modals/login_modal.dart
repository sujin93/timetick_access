
// To parse this JSON data, do
//
//     final loginModal = loginModalFromJson(jsonString);

import 'dart:convert';

LoginModal loginModalFromJson(String str) => LoginModal.fromJson(json.decode(str));

String loginModalToJson(LoginModal data) => json.encode(data.toJson());

class LoginModal {
  bool? success;
  int? adminId;
  String? firstName;
  bool? isLocationAdmin;
  int? companyId;
  String? message;

  LoginModal({
    this.success,
    this.adminId,
    this.firstName,
    this.isLocationAdmin,
    this.companyId,
    this.message,
  });

  LoginModal copyWith({
    bool? success,
    int? adminId,
    String? firstName,
    bool? isLocationAdmin,
    int? companyId,
    String? message,
  }) =>
      LoginModal(
        success: success ?? this.success,
        adminId: adminId ?? this.adminId,
        firstName: firstName ?? this.firstName,
        isLocationAdmin: isLocationAdmin ?? this.isLocationAdmin,
        companyId: companyId ?? this.companyId,
        message: message ?? this.message,
      );

  factory LoginModal.fromJson(Map<String, dynamic> json) => LoginModal(
    success: json["Success"],
    adminId: json["AdminId"],
    firstName: json["FirstName"],
    isLocationAdmin: json["IsLocationAdmin"],
    companyId: json["CompanyId"],
    message: json["Message"],
  );

  Map<String, dynamic> toJson() => {
    "Success": success,
    "AdminId": adminId,
    "FirstName": firstName,
    "IsLocationAdmin": isLocationAdmin,
    "CompanyId": companyId,
    "Message": message,
  };
}
