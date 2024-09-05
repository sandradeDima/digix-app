import 'dart:convert';

class Sala {
  final int id;
  final String codigo;
  final String estado;
  final String descripcion;
  final int dealer;
  final int smallBlind;
  final int bigBlind;
  final int jugadores;
  final int capacidad;

  Sala({
    required this.id,
    required this.codigo,
    required this.estado,
    required this.descripcion,
    required this.dealer,
    required this.smallBlind,
    required this.bigBlind,
    required this.jugadores,
    required this.capacidad,
  });

  factory Sala.fromJson(String str) => Sala.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Sala.fromMap(Map<String, dynamic> json) => Sala(
    id: json["id"],
    codigo: json["codigo"],
    estado: json["estado"],
    descripcion: json["descripcion"],
    dealer: json["dealer"]??0,
    smallBlind: json["small_blind"]??0,
    bigBlind: json["big_blind"]??0,
    jugadores: json["jugadores"],
    capacidad: json["capacidad"],
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "codigo": codigo,
    "estado": estado,
    "descripcion": descripcion,
    "dealer": dealer,
    "small_blind": smallBlind,
    "big_blind": bigBlind,
    "jugadores": jugadores,
    "capacidad": capacidad,
  };
}