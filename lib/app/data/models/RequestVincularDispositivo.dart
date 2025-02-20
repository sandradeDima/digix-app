import 'dart:convert';

class RequestVincularDispositivo {
  final String status;
  final int code;
  final String message;
  final String? codigoMesa;

  RequestVincularDispositivo({
    required this.status,
    required this.code,
    required this.message,
    this.codigoMesa,
  });

  factory RequestVincularDispositivo.fromJson(String str) =>
      RequestVincularDispositivo.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestVincularDispositivo.fromMap(Map<String, dynamic> json) =>
      RequestVincularDispositivo(
        status: json["status"],
        code: json["code"],
        message: json["message"],
        codigoMesa: json["codigo_mesa"] ?? "",
      );

  Map<String, dynamic> toMap() => {
        "status": status,
        "code": code,
        "message": message,
        "codigo_mesa": codigoMesa,
      };
}
