import 'package:meta/meta.dart';
import 'dart:convert';

import 'Jugador.dart';
import 'Partida.dart';

class RequestInfoMesa {
  final String status;
  final int code;
  final String message;
  final Partida partida;
  final List<Jugador> jugadoresPartida;

  RequestInfoMesa({
    required this.status,
    required this.code,
    required this.message,
    required this.partida,
    required this.jugadoresPartida,
  });

  factory RequestInfoMesa.fromJson(String str) => RequestInfoMesa.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestInfoMesa.fromMap(Map<String, dynamic> json) => RequestInfoMesa(
    status: json["status"],
    code: json["code"],
    message: json["message"],
    partida: Partida.fromMap(json["partida"]),
    jugadoresPartida: List<Jugador>.from(json["jugadores_partida"].map((x) => Jugador.fromMap(x))),
  );

  Map<String, dynamic> toMap() => {
    "status": status,
    "code": code,
    "message": message,
    "partida": partida.toMap(),
    "jugadores_partida": List<dynamic>.from(jugadoresPartida.map((x) => x.toMap())),
  };
}




