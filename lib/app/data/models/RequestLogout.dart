import 'dart:convert';

class Requestlogout {
  Requestlogout({
    required this.status,
    required this.code,
    required this.message,
    this.data,
  });
  String status;
  int code;
  String message;
  String? data;

  factory Requestlogout.fromJson(String str) =>
      Requestlogout.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Requestlogout.fromMap(Map<String, dynamic> json) => Requestlogout(
        status: json["status"],
        code: json["code"],
        message: json["message"],
        data: null,
      );

  Map<String, dynamic> toMap() => {
        "status": status,
        "code": code,
        "message": message,
        "data": null,
      };
}
