import 'dart:convert';

class Partida {
  final int id;
  final String codigo;
  final String montoTotalBote;
  final String estadoPartida;
  final int mesaId;
  final String tipoPoker;
  final String estadoJuego;
  final String nombreMesa;
  final String tiempoTurno;
  final int timeBank;
  final int maxTimeBank;

  Partida({
    required this.id,
    required this.codigo,
    required this.montoTotalBote,
    required this.estadoPartida,
    required this.mesaId,
    required this.tipoPoker,
    required this.estadoJuego,
    required this.nombreMesa,
    required this.tiempoTurno,
    required this.timeBank,
    required this.maxTimeBank,
  });

  factory Partida.fromJson(String str) => Partida.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Partida.fromMap(Map<String, dynamic> json) => Partida(
    id: json["id"],
    codigo: json["codigo"],
    montoTotalBote: json["monto_total_bote"].toString(),
    estadoPartida: json["estado_partida"],
    mesaId: json["mesa_id"],
    tipoPoker: json["tipo_poker"],
    estadoJuego: json["estado_juego"],
    nombreMesa: json["nombre_mesa"],
    tiempoTurno: json["tiempo_turno"].toString(),
    timeBank: json["time_bank"],
    maxTimeBank: json["max_time_bank"],
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "codigo": codigo,
    "monto_total_bote": montoTotalBote,
    "estado_partida": estadoPartida,
    "mesa_id": mesaId,
    "tipo_poker": tipoPoker,
    "estado_juego": estadoJuego,
    "nombre_mesa": nombreMesa,
    "tiempo_turno": tiempoTurno,
    "time_bank": timeBank,
    "max_time_bank": maxTimeBank,
  };
}