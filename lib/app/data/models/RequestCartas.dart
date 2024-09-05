import 'package:meta/meta.dart';
import 'dart:convert';

import 'Carta.dart';

class RequestCartas {
  final List<Carta> cartas;

  RequestCartas({
    required this.cartas,
  });

  factory RequestCartas.fromJson(String str) => RequestCartas.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestCartas.fromMap(Map<String, dynamic> json) => RequestCartas(
    cartas: List<Carta>.from(json["cartas"].map((x) => Carta.fromMap(x))),
  );

  Map<String, dynamic> toMap() => {
    "cartas": List<dynamic>.from(cartas.map((x) => x.toMap())),
  };
}


