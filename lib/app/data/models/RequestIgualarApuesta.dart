import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/Carta.dart';

class RequestIgualarApuesta {
  final int pozo;
  final int apuestaGeneral;
  final List<Carta> cartas;

  RequestIgualarApuesta({
    required this.pozo,
    required this.apuestaGeneral,
    required this.cartas,
  });

  factory RequestIgualarApuesta.fromJson(String str) => RequestIgualarApuesta.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestIgualarApuesta.fromMap(Map<String, dynamic> json) => RequestIgualarApuesta(
    pozo: json["pozo"],
    apuestaGeneral: json["apuestaGeneral"],
    cartas: List<Carta>.from(json["cartas"].map((x) => Carta.fromMap(x))),
  );

  Map<String, dynamic> toMap() => {
    "pozo": pozo,
    "apuestaGeneral": apuestaGeneral,
    "cartas": List<dynamic>.from(cartas.map((x) => x.toMap())),
  };
}