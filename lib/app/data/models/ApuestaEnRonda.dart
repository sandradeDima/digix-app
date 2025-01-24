import 'dart:convert';

class Apuestaenronda {
  Apuestaenronda({
    required this.id,
    required this.monto,
    required this.accion_jugador,
    required this.ronda_id,
    required this.user_id,
  });
  int id;
  int monto;
  String accion_jugador;
  int ronda_id;
  int user_id;

  factory Apuestaenronda.fromJson(String str) =>
      Apuestaenronda.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Apuestaenronda.fromMap(Map<String, dynamic> json) => Apuestaenronda(
        id: json["id"],
        monto: json["monto"] is int
            ? json["monto"]
            : int.tryParse(json["monto"].toString()) ?? 0,
        accion_jugador: json["accion_jugador"],
        ronda_id: json["ronda_id"],
        user_id: json["user_id"],
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "monto": monto,
        "accion_jugador": accion_jugador,
        "ronda_id": ronda_id,
        "user_id": user_id,
      };
}
