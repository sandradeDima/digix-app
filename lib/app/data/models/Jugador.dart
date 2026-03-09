import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/Carta.dart';

class Jugador {
  final int id;
  final String name;
  final String username;
  final String email;
  final String saldo;
  final String profilePhotoPath;
  final List<Detalle>? detalle;

  Jugador({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.saldo,
    required this.profilePhotoPath,
    this.detalle,
  });

  factory Jugador.fromJson(String str) => Jugador.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Jugador.fromMap(Map<String, dynamic> json) => Jugador(
        id: json["id"],
        name: json["name"],
        username: json["username"],
        email: json["email"],
        saldo: json["saldo"].toString(),
        profilePhotoPath: json["profile_photo_path"],
        detalle: (json["detalle"] != null)
            ? List<Detalle>.from(json["detalle"].map((x) => Detalle.fromMap(x)))
            : null,
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "username": username,
        "email": email,
        "saldo": saldo,
        "profile_photo_path": profilePhotoPath,
        "detalle": (detalle != null)
            ? List<dynamic>.from(detalle!.map((x) => x.toMap()))
            : null,
      };

  @override
  String toString() {
    return 'Jugador{id: $id, name: $name, username: $username, saldo: $saldo, es_turno: ${detalle?.first.es_turno ?? "N/A"}, apuesta: ${detalle?.first.apuesta ?? "N/A"}}';
  }
}

class Detalle {
  final int id;
  final int partidaId;
  final int userId;
  final int isDealer;
  final int isSmallBlind;
  final int isBigBlind;
  final String montoApuesta;
  final String posicionJugadorEnSilla;
  final String apuesta;
  final List<Carta>? cartas;
  final String es_turno;
  final int? time_banks_restantes;

  Detalle({
    required this.id,
    required this.partidaId,
    required this.userId,
    required this.isDealer,
    required this.isSmallBlind,
    required this.isBigBlind,
    required this.montoApuesta,
    required this.posicionJugadorEnSilla,
    required this.apuesta,
    required this.es_turno,
    this.cartas,
    this.time_banks_restantes,
  });

  factory Detalle.fromJson(String str) => Detalle.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Detalle.fromMap(Map<String, dynamic> json) => Detalle(
        id: json["id"],
        partidaId: json["partida_id"],
        userId: json["user_id"],
        isDealer: json["is_dealer"],
        isSmallBlind: json["is_small_blind"],
        isBigBlind: json["is_big_blind"],
        montoApuesta: json["monto_apuesta"].toString(),
        posicionJugadorEnSilla: json["posicion_jugador_en_silla"],
        apuesta: json["apuesta"].toString(),
        cartas: (json["cartas"] != null)
            ? List<Carta>.from(json["cartas"].map((x) => Carta.fromMap(x)))
            : null,
        es_turno: json["es_turno"],
        time_banks_restantes: (json["time_banks_restantes"] != null)
            ? json["time_banks_restantes"]
            : 0,
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "partida_id": partidaId,
        "user_id": userId,
        "is_dealer": isDealer,
        "is_small_blind": isSmallBlind,
        "is_big_blind": isBigBlind,
        "monto_apuesta": montoApuesta,
        "posicion_jugador_en_silla": posicionJugadorEnSilla,
        "apuesta": apuesta,
        "cartas": (cartas != null)
            ? List<Carta>.from(cartas!.map((x) => x.toMap()))
            : null,
        "es_turno": es_turno,
        "time_banks_restantes": time_banks_restantes,
      };
}
