import 'package:meta/meta.dart';
import 'dart:convert';

import 'Jugador.dart';

class RequestLogin {
  final String status;
  final Jugador jugador;
  final String token;
  final String message;

  RequestLogin({
    required this.status,
    required this.jugador,
    required this.token,
    required this.message,
  });

  factory RequestLogin.fromJson(String str) => RequestLogin.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestLogin.fromMap(Map<String, dynamic> json) => RequestLogin(
    status: json["status"],
    jugador: Jugador.fromMap(json["jugador"]),
    token: json["token"],
    message: json["message"],
  );

  Map<String, dynamic> toMap() => {
    "status": status,
    "jugador": jugador.toMap(),
    "token": token,
    "message": message,
  };
}


