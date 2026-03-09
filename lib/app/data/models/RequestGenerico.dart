import 'dart:convert';

class RequestGenerico {
  final String status;
  final String code;
  final String message;
  final dynamic data;

  RequestGenerico({
    required this.status,
    required this.code,
    required this.message,
    this.data,
  });

  factory RequestGenerico.fromJson(String str) =>
      RequestGenerico.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestGenerico.fromMap(Map<String, dynamic> json) => RequestGenerico(
        status: json["status"]?.toString() ?? "",
        code: json["code"]?.toString() ?? "",
        message: json["message"]?.toString() ?? "",
        data: json["data"],
      );

  Map<String, dynamic> toMap() => {
        "status": status,
        "code": code,
        "message": message,
        "data": data,
      };
}
