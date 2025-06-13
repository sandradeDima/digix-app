import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/ApuestaEnRonda.dart';

class Requestapuesta {
  Requestapuesta({
    required this.status,
    required this.code,
    required this.message,
    this.data,
  });
  String status;
  int code;
  String message;
  Apuestaenronda? data;

  factory Requestapuesta.fromJson(String str) =>
      Requestapuesta.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Requestapuesta.fromMap(Map<String, dynamic> json) => Requestapuesta(
        status: json["status"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null ? null : Apuestaenronda.fromMap(json["data"]),
      );

  Map<String, dynamic> toMap() => {
        "status": status,
        "code": code,
        "message": message,
        "data": data!.toMap(),
      };
}
