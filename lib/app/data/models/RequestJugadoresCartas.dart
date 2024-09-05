import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';

class RequestJugadoresCartas {
  final List<Jugador> jugadores;

  RequestJugadoresCartas({
    required this.jugadores,
  });

  factory RequestJugadoresCartas.fromJson(String str) => RequestJugadoresCartas.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestJugadoresCartas.fromMap(Map<String, dynamic> json) => RequestJugadoresCartas(
    jugadores: List<Jugador>.from(json["jugadores"].map((x) => Jugador.fromMap(x))),
  );

  Map<String, dynamic> toMap() => {
    "jugadores": List<dynamic>.from(jugadores.map((x) => x.toMap())),
  };
}