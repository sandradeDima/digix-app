import 'dart:convert';

// Main response class for unified poker table data
class AgentResponse {
  final Mesa mesa;
  final Partida partida;

  AgentResponse({
    required this.mesa,
    required this.partida,
  });

  factory AgentResponse.fromJson(String str) =>
      AgentResponse.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory AgentResponse.fromMap(Map<String, dynamic> json) => AgentResponse(
        mesa: Mesa.fromMap(json["mesa"] ?? {}),
        partida: Partida.fromMap(json["partida"] ?? {}),
      );

  Map<String, dynamic> toMap() => {
        "mesa": mesa.toMap(),
        "partida": partida.toMap(),
      };
}

// Table information class
class Mesa {
  final int id;
  final String mesa_id;
  final String estado; //"activa", "inactiva",
  final String modalidad;
  final String modo_juego;
  final String rondaActual; //"river", "turn", "flop", "preflop"
  final int boteTotal;
  final int tiempoTurno;
  final int smallBlind;
  final int bigBlind;

  Mesa({
    required this.id,
    required this.mesa_id,
    required this.estado,
    required this.modalidad,
    required this.modo_juego,
    required this.rondaActual,
    required this.boteTotal,
    required this.tiempoTurno,
    required this.smallBlind,
    required this.bigBlind,
  });

  factory Mesa.fromJson(String str) => Mesa.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Mesa.fromMap(Map<String, dynamic> json) => Mesa(
        id: _toInt(json["id"]),
        mesa_id: json["mesa_id"]?.toString() ?? "",
        estado:
            json["estado"]?.toString() ?? json["estado_mesa"]?.toString() ?? "",
        modalidad: json["modalidad"]?.toString() ?? "",
        modo_juego: json["modo_juego"]?.toString() ?? "semi_automatica",
        rondaActual: json["ronda_actual"]?.toString() ?? "",
        boteTotal: _toInt(json["bote_total"]),
        tiempoTurno: _toInt(json["tiempoTurno"] ?? json["tiempo_turno"]),
        smallBlind: _toInt(json["small_blind"]),
        bigBlind: _toInt(json["big_blind"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "mesa_id": mesa_id,
        "estado": estado,
        "modalidad": modalidad,
        "modo_juego": modo_juego,
        "ronda_actual": rondaActual,
        "bote_total": boteTotal,
        "tiempoTurno": tiempoTurno,
        "small_blind": smallBlind,
        "big_blind": bigBlind,
      };
}

// Game information class
class Partida {
  final int id;
  final int mesa_id;
  final String estado_partida;
  final String rondaActual;
  final List<Jugador> jugadores;
  final List<Jugador> jugadores_espera;
  final CartasComunitarias cartasComunitarias;
  final List<Pozo> pozos;
  final List<Ganador> ganadores;
  final TurnoActual turno_actual;
  final String estado;
  final FaseSiguientePartida fase_siguiente_partida;

  Partida({
    required this.id,
    required this.mesa_id,
    required this.estado_partida,
    required this.rondaActual,
    required this.jugadores,
    required this.jugadores_espera,
    required this.cartasComunitarias,
    required this.pozos,
    required this.ganadores,
    required this.turno_actual,
    required this.estado,
    required this.fase_siguiente_partida,
  });

  factory Partida.fromJson(String str) => Partida.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Partida.fromMap(Map<String, dynamic> json) => Partida(
        id: _toInt(json["id"]),
        mesa_id: _toInt(json["mesa_id"]),
        estado_partida: json["estado_partida"]?.toString() ?? "",
        rondaActual: json["ronda_actual"]?.toString() ?? "",
        jugadores: List<Jugador>.from(
            (json["jugadores"] ?? []).map((x) => Jugador.fromMap(x))),
        jugadores_espera: List<Jugador>.from(
            (json["jugadores_espera"] ?? []).map((x) => Jugador.fromMap(x))),
        cartasComunitarias:
            CartasComunitarias.fromMap(json["cartas_comunitarias"] ?? {}),
        pozos:
            List<Pozo>.from((json["pozos"] ?? []).map((x) => Pozo.fromMap(x))),
        ganadores: List<Ganador>.from(
            (json["ganadores"] ?? []).map((x) => Ganador.fromMap(x))),
        turno_actual: TurnoActual.fromMap(json["turno_actual"] ?? {}),
        fase_siguiente_partida: FaseSiguientePartida.fromMap(
            json["fase_siguiente_partida"] ?? {}),
        estado: json["estado"]?.toString() ??
            json["estado_partida"]?.toString() ??
            "",
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "mesa_id": mesa_id,
        "ronda_actual": rondaActual,
        "jugadores": List<dynamic>.from(jugadores.map((x) => x.toMap())),
        "jugadores_espera":
            List<dynamic>.from(jugadores_espera.map((x) => x.toMap())),
        "cartas_comunitarias": cartasComunitarias.toMap(),
        "pozos": List<dynamic>.from(pozos.map((x) => x.toMap())),
        "ganadores": List<dynamic>.from(ganadores.map((x) => x.toMap())),
        "turno_actual": turno_actual.toMap(),
        "fase_siguiente_partida": fase_siguiente_partida.toMap(),
        "estado_partida": estado_partida,
      };
}

// Player class
class Jugador {
  final int id;
  final String name;
  final String username;
  final String email;
  final int saldo;
  final String avatar;
  final String estado_jugador;
  final int posicion_silla;
  final bool is_dealer;
  final bool is_small_blind;
  final bool is_big_blind;
  final int apuesta_ronda;
  final int apuesta_partida;
  final List<Carta> cartas_privadas;
  final bool es_turno;
  final int time_banks_restantes;
  final bool listo_siguiente_partida;

  Jugador({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.saldo,
    required this.avatar,
    required this.estado_jugador,
    required this.posicion_silla,
    required this.is_dealer,
    required this.is_small_blind,
    required this.is_big_blind,
    required this.apuesta_ronda,
    required this.apuesta_partida,
    required this.cartas_privadas,
    required this.es_turno,
    required this.time_banks_restantes,
    required this.listo_siguiente_partida,
  });

  factory Jugador.fromJson(String str) => Jugador.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Jugador.fromMap(Map<String, dynamic> json) => Jugador(
        id: _toInt(json["id"]),
        name: json["name"]?.toString() ?? "",
        username: json["username"]?.toString() ?? "",
        email: json["email"]?.toString() ?? "",
        saldo: _toInt(json["saldo"]),
        avatar: json["avatar"]?.toString() ?? "",
        estado_jugador: json["estado_jugador"]?.toString() ?? "",
        posicion_silla: _toInt(json["posicion_silla"]),
        is_dealer: _toBool(json["is_dealer"]),
        is_small_blind: _toBool(json["is_small_blind"]),
        is_big_blind: _toBool(json["is_big_blind"]),
        apuesta_ronda: _toInt(json["apuesta_ronda"]),
        apuesta_partida: _toInt(json["apuesta_partida"]),
        cartas_privadas: List<Carta>.from(
            (json["cartas_privadas"] ?? []).map((x) => Carta.fromMap(x))),
        es_turno: _toBool(json["es_turno"]),
        time_banks_restantes: _toInt(json["time_banks_restantes"]),
        listo_siguiente_partida: _toBool(json["listo_siguiente_partida"]),
      );

  Map<String, dynamic> toMap() => {
        "id": id,
        "name": name,
        "username": username,
        "email": email,
        "saldo": saldo,
        "avatar": avatar,
        "estado_jugador": estado_jugador,
        "posicion_silla": posicion_silla,
        "is_dealer": is_dealer,
        "is_small_blind": is_small_blind,
        "is_big_blind": is_big_blind,
        "apuesta_ronda": apuesta_ronda,
        "apuesta_partida": apuesta_partida,
        "cartas_privadas":
            List<dynamic>.from(cartas_privadas.map((x) => x.toMap())),
        "es_turno": es_turno,
        "time_banks_restantes": time_banks_restantes,
        "listo_siguiente_partida": listo_siguiente_partida,
      };
}

class FaseSiguientePartida {
  final bool activa;
  final String modo_juego;
  final String deadline_at;
  final int segundos_restantes;
  final int jugadores_listos;
  final int jugadores_totales;
  final int jugadores_minimos;

  const FaseSiguientePartida({
    required this.activa,
    required this.modo_juego,
    required this.deadline_at,
    required this.segundos_restantes,
    required this.jugadores_listos,
    required this.jugadores_totales,
    required this.jugadores_minimos,
  });

  factory FaseSiguientePartida.fromMap(Map<String, dynamic> json) {
    return FaseSiguientePartida(
      activa: _toBool(json["activa"]),
      modo_juego: json["modo_juego"]?.toString() ?? "semi_automatica",
      deadline_at: json["deadline_at"]?.toString() ?? "",
      segundos_restantes: _toInt(json["segundos_restantes"]),
      jugadores_listos: _toInt(json["jugadores_listos"]),
      jugadores_totales: _toInt(json["jugadores_totales"]),
      jugadores_minimos: _toInt(json["jugadores_minimos"]),
    );
  }

  Map<String, dynamic> toMap() => {
        "activa": activa,
        "modo_juego": modo_juego,
        "deadline_at": deadline_at,
        "segundos_restantes": segundos_restantes,
        "jugadores_listos": jugadores_listos,
        "jugadores_totales": jugadores_totales,
        "jugadores_minimos": jugadores_minimos,
      };
}

// Card class
class Carta {
  final String valor;
  final String palo;

  Carta({
    required this.valor,
    required this.palo,
  });

  factory Carta.fromJson(String str) => Carta.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Carta.fromMap(Map<String, dynamic> json) => Carta(
        valor: json["valor"]?.toString() ?? "",
        palo: json["palo"]?.toString() ?? "",
      );

  Map<String, dynamic> toMap() => {
        "valor": valor,
        "palo": palo,
      };
}

// Community cards class
class CartasComunitarias {
  final String ronda_actual;
  final List<Carta> flop;
  final List<Carta> turn;
  final List<Carta> river;

  CartasComunitarias({
    required this.ronda_actual,
    required this.flop,
    required this.turn,
    required this.river,
  });

  factory CartasComunitarias.fromJson(String str) =>
      CartasComunitarias.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory CartasComunitarias.fromMap(Map<String, dynamic> json) =>
      CartasComunitarias(
        ronda_actual: json["ronda_actual"]?.toString() ?? "",
        flop:
            List<Carta>.from((json["flop"] ?? []).map((x) => Carta.fromMap(x))),
        turn:
            List<Carta>.from((json["turn"] ?? []).map((x) => Carta.fromMap(x))),
        river: List<Carta>.from(
            (json["river"] ?? []).map((x) => Carta.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "ronda_actual": ronda_actual,
        "flop": List<dynamic>.from(flop.map((x) => x.toMap())),
        "turn": List<dynamic>.from(turn.map((x) => x.toMap())),
        "river": List<dynamic>.from(river.map((x) => x.toMap())),
      };
}

// Pot class
class Pozo {
  final int pot_id;
  final String tipo;
  final int monto;
  final String estado;
  final List<JugadorElegible> jugadoresElegibles;

  Pozo({
    required this.pot_id,
    required this.tipo,
    required this.monto,
    required this.estado,
    required this.jugadoresElegibles,
  });

  factory Pozo.fromJson(String str) => Pozo.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Pozo.fromMap(Map<String, dynamic> json) => Pozo(
        pot_id: json["pot_id"] ?? 0,
        tipo: json["tipo"] ?? "",
        monto: json["monto"] ?? 0,
        estado: json["estado"] ?? "",
        jugadoresElegibles: List<JugadorElegible>.from(
            (json["jugadores_elegibles"] ?? [])
                .map((x) => JugadorElegible.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "pot_id": pot_id,
        "tipo": tipo,
        "monto": monto,
        "estado": estado,
        "jugadores_elegibles":
            List<dynamic>.from(jugadoresElegibles.map((x) => x.toMap())),
      };
}

// Eligible player for pot class
class JugadorElegible {
  final int user_id;
  final int monto_contribuido;

  JugadorElegible({
    required this.user_id,
    required this.monto_contribuido,
  });

  factory JugadorElegible.fromJson(String str) =>
      JugadorElegible.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory JugadorElegible.fromMap(Map<String, dynamic> json) => JugadorElegible(
        user_id: json["user_id"] ?? 0,
        monto_contribuido: json["monto_contribuido"] ?? 0,
      );

  Map<String, dynamic> toMap() => {
        "user_id": user_id,
        "monto_contribuido": monto_contribuido,
      };
}

// Winner class
class Ganador {
  final int pot_id;
  final int user_id;
  final int monto_ganado;
  final String jugada;
  final List<Carta> cartas_finales;

  Ganador({
    required this.pot_id,
    required this.user_id,
    required this.monto_ganado,
    required this.jugada,
    required this.cartas_finales,
  });

  factory Ganador.fromJson(String str) => Ganador.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Ganador.fromMap(Map<String, dynamic> json) => Ganador(
        pot_id: json["pot_id"] ?? 0,
        user_id: json["user_id"] ?? 0,
        monto_ganado: json["monto_ganado"] ?? 0,
        jugada: json["jugada"] ?? "",
        cartas_finales: List<Carta>.from(
            (json["cartas_finales"] ?? []).map((x) => Carta.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "pot_id": pot_id,
        "user_id": user_id,
        "monto_ganado": monto_ganado,
        "jugada": jugada,
        "cartas_finales":
            List<dynamic>.from(cartas_finales.map((x) => x.toMap())),
      };
}

// Current turn class
class TurnoActual {
  final int? jugador_id;
  final String fase;
  final List<String> acciones_permitidas;

  TurnoActual({
    this.jugador_id,
    required this.fase,
    required this.acciones_permitidas,
  });

  factory TurnoActual.fromJson(String str) =>
      TurnoActual.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory TurnoActual.fromMap(Map<String, dynamic> json) => TurnoActual(
        jugador_id: json.containsKey("jugador_id")
            ? _toNullableInt(json["jugador_id"])
            : null,
        fase: json["fase"]?.toString() ?? "",
        acciones_permitidas: List<String>.from(
            (json["acciones_permitidas"] ?? []).map((e) => e.toString())),
      );

  Map<String, dynamic> toMap() => {
        "jugador_id": jugador_id,
        "fase": fase,
        "acciones_permitidas": acciones_permitidas,
      };
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _toNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool _toBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.toLowerCase().trim();
    return normalized == "true" ||
        normalized == "1" ||
        normalized == "yes" ||
        normalized == "si";
  }
  return false;
}
