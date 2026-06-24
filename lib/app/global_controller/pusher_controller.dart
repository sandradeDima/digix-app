import 'dart:convert';
import 'dart:developer';
import 'dart:ffi';

import 'package:com.dima.digixpoker/app/data/models/Carta.dart';
import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/Partida.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestInfoMesa.dart';
import 'package:com.dima.digixpoker/app/data/models/SidePots.dart';
import 'package:com.dima.digixpoker/app/modules/home_vertical/home_vertical_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../utils/constants.dart';

class PusherController extends GetxController {
  final PusherChannelsFlutter pusher = Get.find<PusherChannelsFlutter>();
  final _storage = Get.find<FlutterSecureStorage>();
  Rx<Jugador>? jugador1;
  Rx<Jugador>? jugador2;
  Rx<Jugador>? jugador3;
  Rx<Jugador>? jugador4;
  Rx<Jugador>? jugador5;
  Rx<Jugador>? jugador6;
  Rx<Jugador>? jugador7;
  Rx<Jugador>? jugador8;
  Rx<Jugador>? jugador9;
  Rx<Jugador>? jugadorLocal;
  List<Jugador> jugadores = [];
  List<Carta> cartas_comunitarias = [];

  var en_espera = false.obs;
  var ronda_finalizada = false.obs;
  var datosOk = false.obs;
  var esperando_dealer = false.obs;
  var jugador_retirado = false.obs;
  var nueva_ronda_iniciando = false.obs;
  var countdown_ronda = 5.obs;

  iniciarPusher() async {
    if (pusher.connectionState == "DISCONNECTED") {
      print("pusher.connectionState: ${pusher.connectionState}");
      await pusher.init(
        apiKey: PUSHER_APP_KEY,
        cluster: PUSHER_APP_CLUSTER,
        onEvent: onEvent,
        onConnectionStateChange: (state, error) {
          print("pusher.connectionState: ${state}");
        },
        onError: (error, code, data) {
          print("pusher.error: ${error}");
          print("pusher.code: ${code}");
          print("pusher.data: ${data}");
        },
      );
    }
    await pusher.connect();
    print("pusher.connectionState: ${pusher.connectionState}");
  }

  void onEvent(PusherEvent event) async {
    print("llega al evento onEvent");
    print(event.eventName);
    print(event);

    ///iniciar partida
    ///
    // print(
    //     "este es el evento desde el pusher /////////////////////////////////////////////////////////////////////////");
    // print(event);
    if (event.eventName == "actualizar-juego") {
      print("llega al evento actualizar-juego");
      Map<String, dynamic> response = json.decode(event.data);
      await _aplicarActualizarJuego(response);
    }
    if (event.eventName == "match_updated") {
      // TODO(compat-rollout): temporary logging for unified match_updated rollout.
      print("[compat-rollout][flutter][match_updated][incoming]");
      try {
        final Map<String, dynamic> payload = _decodeEventData(event.data);
        print(
            "[compat-rollout][flutter][match_updated][payload] mesa_id=${payload["mesa_id"]}");
        final Map<String, dynamic> snapshot = _asMap(payload["snapshot"]);
        if (snapshot.isNotEmpty) {
          final adapted = _adaptarSnapshotMatchUpdated(snapshot);
          try {
            await _aplicarActualizarJuego(adapted);
            print("[compat-rollout][flutter][match_updated][apply][ok]");
          } catch (e) {
            print("[compat-rollout][flutter][match_updated][apply][fail] $e");
          }
        } else {
          print(
              "[compat-rollout][flutter][match_updated][apply][fail] snapshot_missing_or_invalid");
        }
      } catch (e) {
        print("[compat-rollout][flutter][match_updated][decode][fail] $e");
      }
    }
    if (event.eventName == "mostrar-cartas-comunitarias") {
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print("es el turno del jugador al mostrar las cartas");
        Get.find<HomeVerticalController>().pauseTimer();
      }
      Map<String, dynamic> response = json.decode(event.data);
      cartas_comunitarias = List<Carta>.from(
          response["cartas_comunitarias"].map((x) => Carta.fromMap(x)));
      print(cartas_comunitarias);
      // Flip the first 3 cards (flop) in sequence, resetting any that are already flipped
      await Get.find<HomeVerticalController>().flipCardsInSequence([0, 1, 2]);
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print("es el turno del jugador al mostrar las cartas");
        Get.find<HomeVerticalController>().startTimer();
      }
      Get.find<HomeVerticalController>().getInfoMesa();
    }
    if (event.eventName == "mostrar-cartas-comunitarias-turn") {
      print("llega al evento mostrar-cartas-comunitarias-turn");
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print(
            "es el turno del jugador al mostrar las cartas en el turn ----------------------------------------");
        Get.find<HomeVerticalController>().pauseTimer();
      }
      Map<String, dynamic> response = json.decode(event.data);
      cartas_comunitarias = List<Carta>.from(
          response["cartas_comunitarias"].map((x) => Carta.fromMap(x)));
      print(cartas_comunitarias);
      // Flip only the new cards that aren't already flipped (for turn, just flip the 4th card if not flipped)
      await Get.find<HomeVerticalController>().flipNewCards([0, 1, 2, 3]);
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print("es el turno del jugador al mostrar las cartas");
        Get.find<HomeVerticalController>().startTimer();
      }
      Get.find<HomeVerticalController>().getInfoMesa();
    }
    if (event.eventName == "mostrar-cartas-comunitarias-river") {
      print("llega al evento mostrar-cartas-comunitarias-river");
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print(
            "es el turno del jugador al mostrar las cartas en el river---------------------------------------------------");
        Get.find<HomeVerticalController>().pauseTimer();
      }
      Map<String, dynamic> response = json.decode(event.data);
      cartas_comunitarias = List<Carta>.from(
          response["cartas_comunitarias"].map((x) => Carta.fromMap(x)));
      print(cartas_comunitarias);
      // Flip only the new cards that aren't already flipped (for river, just flip the 5th card if not flipped)
      await Get.find<HomeVerticalController>().flipNewCards([0, 1, 2, 3, 4]);
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print("es el turno del jugador al mostrar las cartas");
        Get.find<HomeVerticalController>().startTimer();
      }
      Get.find<HomeVerticalController>().getInfoMesa();
    }
    if (event.eventName == "finalizar-ronda") {
      this.ronda_finalizada.value = true;
      print("llega al evento ronda-finalizada");
      update(["juego"]);
    }
    if (event.eventName == "ganador-designado") {
      // this.ronda_finalizada.value = false;
      // update(["juego"]);
      Map<String, dynamic> response = json.decode(event.data);
      String ganador = response["ganador"].toString();
      print("este es el ganador de la ronda: $ganador");
      if (jugadorLocal!.value.id == ganador) {
        Get.find<HomeVerticalController>()
            .MostrarMensajeGanador(ganador, true, jugadorLocal!.value);
      } else {
        Get.find<HomeVerticalController>()
            .MostrarMensajeGanador(ganador, false, jugadorLocal!.value);
      }
    }
    if (event.eventName == "esperando-dealer") {
      print("llega al evento esperando-dealer");
      Map<String, dynamic> response = json.decode(event.data);
      print("response: $response");
      bool esperando_dealer = response["esperando-dealer"];
      if (esperando_dealer) {
        if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
          print("es el turno del jugador al esperar al dealer");
          Get.find<HomeVerticalController>().pauseTimer();
        }
        this.esperando_dealer.value = true;
      } else {
        if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
          print("es el turno del jugador al esperar al dealer");
          Get.find<HomeVerticalController>().startTimer();
        }
        this.esperando_dealer.value = false;
      }
      update(["juego"]);
    }
    if (event.eventName == "reiniciar-ronda") {
      print("llega al evento reiniciar-ronda");
      Map<String, dynamic> response = json.decode(event.data);
      print("response: $response");
      this.ronda_finalizada.value = false;
      this.esperando_dealer.value = false;
      // Clear community cards for the new round
      cartas_comunitarias = [];
      update(["juego"]);
      //reset all cards to show the black texture (original state)
      Get.find<HomeVerticalController>().resetAllCards();
      //reset the timer
      Get.find<HomeVerticalController>().initializeTiempoTurno("0");
      Get.find<HomeVerticalController>().pauseTimer();
      //reset the apuesta mayor
      Get.find<HomeVerticalController>().apuestaMayor = 0;
      //start the new round countdown
      Get.find<HomeVerticalController>().startNewRoundCountdown();
      //get info from the server
      Get.find<HomeVerticalController>().getInfoMesa();
      update(["juego"]);
    }

    if (event.eventName == "jugador-retirado") {
      print("llega al evento jugador-retirado");
      Map<String, dynamic> response = json.decode(event.data);
      String jugador_retirado = response["jugador_retirado"].toString();
      print("este es el jugador retirado: $jugador_retirado");

      if (jugador_retirado == jugadorLocal!.value.id) {
        this.jugador_retirado.value = true;
        update(["juego"]);
      }
      if (jugador_retirado == "-1") {
        //limpia al reiniciar la ronda
        this.jugador_retirado.value = false;
        update(["juego"]);
      }
    }
  }

  Future<void> _aplicarActualizarJuego(Map<String, dynamic> response) async {
    if (ronda_finalizada.value == true) {
      ronda_finalizada.value = false;
      update(["juego"]);
    }

    print("este es el response");
    debugPrint(jsonEncode(response), wrapWidth: 1024);
    print("---------------------------------- llega aqui");

    Partida partida = Partida.fromMap(response["partida"]);
    String nro_ronda = (response["nro_ronda"]).toString();
    print("este es el nro de ronda: $nro_ronda");
    Get.find<HomeVerticalController>().ronda = nro_ronda.toString();
    Get.find<HomeVerticalController>().partida = partida;
    en_espera.value = partida.estadoPartida == "en_espera";
    if (Get.find<HomeVerticalController>().tiempoTurno == null ||
        Get.find<HomeVerticalController>().tiempoTurno == 0) {
      Get.find<HomeVerticalController>()
          .initializeTiempoTurno(partida.tiempoTurno);
    }

    Get.find<HomeVerticalController>().montoBote = partida.montoTotalBote;
    final jugadoresPayload = _mezclarJugadoresPayload(
      response["jugadores"],
      response["jugadores_espera"],
    );
    jugadores = List<Jugador>.from(
      jugadoresPayload.map((x) => Jugador.fromMap(_asMap(x))),
    );
    print(
        "[jugadores][sync] activos=${_asList(response["jugadores"]).length} espera=${_asList(response["jugadores_espera"]).length} total=${jugadores.length}");
    print("este es el listado de jugadores: ${jugadores.toString()}");
    await Get.find<HomeVerticalController>().determinarTotales();
    await obtenerApuestaMayor();
    await asignarJugadores();
    jugadorLocal!.refresh();
    print("este es el jugador local: ${jugadorLocal!.value.toString()}");
    print(
        "este es el detalle del jugador local: ${jugadorLocal!.value.detalle!.first.toString()}");
    print(
        "este es el time banks restantes: ${jugadorLocal!.value.detalle!.first.time_banks_restantes}");
    if (jugadorLocal!.value.detalle!.first.time_banks_restantes != null) {
      print(
          "este es el time banks restantes: ${jugadorLocal!.value.detalle!.first.time_banks_restantes}");
      Get.find<HomeVerticalController>().timeBanksRestantes =
          jugadorLocal!.value.detalle!.first.time_banks_restantes ?? 0;
    }

    if (jugadorLocal!.value.detalle!.first.cartas!.isNotEmpty) {
      datosOk.value = true;
    }
    if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
      print("es el turno del jugador");
      if (esperando_dealer.value == false) {
        print("es el turno del jugador");
        Get.find<HomeVerticalController>().startTimer();
      }
    }
    Get.find<HomeVerticalController>().recalcularSaldo();
    Get.find<HomeVerticalController>().distribuirSaldoaFichas();
    var sidePots = Get.find<HomeVerticalController>().sidePots;
    sidePots.clear();
    sidePots.addAll(
      (response['sidePots'] as List<dynamic>? ?? [])
          .where(
            (pot) => (pot['eligible_players'] as List<dynamic>? ?? [])
                .any((pl) => pl['user_id'] == jugadorLocal!.value.id),
          )
          .map((pot) => SidePot(
                _toInt(pot['amount']),
                (pot['eligible_players'] as List<dynamic>)
                    .take(2)
                    .map((pl) => pl['profile_photo_path'] as String)
                    .toList(),
              ))
          .toList(),
    );
    // Auto-reveal community cards from match_updated snapshot.
    // Compare incoming cards count vs current to flip only new ones.
    final incomingCartas = (response["cartas_comunitarias"] as List<dynamic>?)
        ?.map((x) => Carta.fromMap(x is Map<String, dynamic> ? x : {}))
        .toList();
    if (incomingCartas != null && incomingCartas.isNotEmpty) {
      final prevCount = cartas_comunitarias.length;
      final newCount = incomingCartas.length;
      if (newCount > prevCount) {
        cartas_comunitarias = incomingCartas;
        if (prevCount == 0 && newCount >= 3) {
          // Flop: flip first 3 cards
          await Get.find<HomeVerticalController>()
              .flipCardsInSequence([0, 1, 2]);
        } else if (prevCount <= 3 && newCount == 4) {
          // Turn: flip 4th card
          await Get.find<HomeVerticalController>().flipNewCards([0, 1, 2, 3]);
        } else if (prevCount <= 4 && newCount == 5) {
          // River: flip 5th card
          await Get.find<HomeVerticalController>()
              .flipNewCards([0, 1, 2, 3, 4]);
        }
      }
    }

    update(["mesaVerde", "mesaGeneral", "pots"]);

    update(["mesaVerde", "mesaGeneral"]);

    // Detect esperando_ganador state from match_updated to show
    // "Esperando decision de ganador" overlay on devices automatically.
    if (partida.estadoPartida == "esperando_ganador") {
      ronda_finalizada.value = true;
      Get.find<HomeVerticalController>().pauseTimer();
      update(["juego"]);
    } else if (ronda_finalizada.value == true &&
        partida.estadoPartida != "esperando_ganador") {
      // Clear the overlay when partida moves out of esperando_ganador
      ronda_finalizada.value = false;
      update(["juego"]);
    }

    print("este es el estado de la partida ${partida.estadoPartida}");
  }

  Map<String, dynamic> _adaptarSnapshotMatchUpdated(
      Map<String, dynamic> snapshot) {
    final mesa = _asMap(snapshot["mesa"]);
    final partida = _asMap(snapshot["partida"]);
    final jugadoresSnapshot = _mezclarJugadoresPayload(
      partida["jugadores"],
      partida["jugadores_espera"],
    );

    final jugadoresAdaptados = jugadoresSnapshot.map((jugadorRaw) {
      final jugador = _asMap(jugadorRaw);
      final cartasPrivadas =
          _asList(jugador["cartas_privadas"]).map((cartaRaw) {
        final carta = _asMap(cartaRaw);
        return {
          "valor": carta["valor"]?.toString() ?? "",
          "palo": carta["palo"]?.toString() ?? "",
        };
      }).toList();

      return {
        "id": _toInt(jugador["id"]),
        "name": jugador["name"]?.toString() ?? "",
        "username": jugador["username"]?.toString() ?? "",
        "email": jugador["email"]?.toString() ?? "",
        "saldo": (jugador["saldo"] ?? "0").toString(),
        "estado_jugador": jugador["estado_jugador"]?.toString() ?? "",
        "profile_photo_path": jugador["profile_photo_path"]?.toString() ??
            jugador["avatar"]?.toString() ??
            "",
        "detalle": [
          {
            "id": _toInt(jugador["id"]),
            "partida_id": _toInt(partida["id"]),
            "user_id": _toInt(jugador["id"]),
            "is_dealer": _boolToInt(jugador["is_dealer"]),
            "is_small_blind": _boolToInt(jugador["is_small_blind"]),
            "is_big_blind": _boolToInt(jugador["is_big_blind"]),
            "monto_apuesta": (jugador["apuesta_partida"] ?? 0).toString(),
            "posicion_jugador_en_silla":
                (jugador["posicion_silla"] ?? 0).toString(),
            "apuesta": (jugador["apuesta_ronda"] ?? 0).toString(),
            "cartas": cartasPrivadas,
            "es_turno": _boolToInt(jugador["es_turno"]).toString(),
            "time_banks_restantes": _toInt(jugador["time_banks_restantes"]),
            "estado_jugador": jugador["estado_jugador"]?.toString() ?? "",
            "listo_siguiente_partida":
                _boolToInt(jugador["listo_siguiente_partida"]),
          }
        ],
      };
    }).toList();

    // Extract community cards from snapshot (flop/turn/river arrays)
    final cartasComSnapshot = _asMap(partida["cartas_comunitarias"] is Map
        ? partida["cartas_comunitarias"]
        : {});
    final List<Map<String, dynamic>> cartasComAdaptadas = [];
    for (final roundName in ["flop", "turn", "river"]) {
      final roundCards = _asList(cartasComSnapshot[roundName]);
      for (final c in roundCards) {
        final carta = _asMap(c);
        cartasComAdaptadas.add({
          "valor": carta["valor"]?.toString() ?? "",
          "palo": carta["palo"]?.toString() ?? "",
        });
      }
    }

    final pozosSnapshot = _asList(partida["pozos"]);
    final sidePots = pozosSnapshot.map((pozoRaw) {
      final pozo = _asMap(pozoRaw);
      final eligibleRaw = _asList(
        pozo["eligible_players"] ?? pozo["elegible_players"],
      );

      final eligiblePlayers = eligibleRaw.map((playerRaw) {
        final player = _asMap(playerRaw);
        return {
          "user_id": _toInt(player["user_id"]),
          "profile_photo_path": player["profile_photo_path"]?.toString() ??
              player["avatar"]?.toString() ??
              "",
        };
      }).toList();

      return {
        "amount": _toInt(pozo["amount"] ?? pozo["monto"]),
        "eligible_players": eligiblePlayers,
      };
    }).toList();

    return {
      "partida": {
        "id": _toInt(partida["id"]),
        "codigo": mesa["mesa_id"]?.toString() ?? "",
        "monto_total_bote": (mesa["bote_total"] ?? 0).toString(),
        "estado_partida": partida["estado_partida"]?.toString() ?? "",
        "mesa_id": _toInt(partida["mesa_id"] ?? mesa["id"]),
        "tipo_poker": mesa["modalidad"]?.toString() ?? "",
        "estado_juego": partida["estado"]?.toString() ??
            mesa["estado_mesa"]?.toString() ??
            partida["estado_partida"]?.toString() ??
            "",
        "nombre_mesa": mesa["mesa_id"]?.toString() ?? "",
        "tiempo_turno": (mesa["tiempo_turno"] ?? 0).toString(),
        "time_bank": _toInt(mesa["time_bank"]),
        "max_time_bank": _toInt(mesa["max_time_bank"]),
      },
      "jugadores": jugadoresAdaptados,
      "nro_ronda": _mapearNroRonda(partida["ronda_actual"]),
      "sidePots": sidePots,
      "cartas_comunitarias": cartasComAdaptadas,
    };
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  Map<String, dynamic> _decodeEventData(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    if (value is String && value.isNotEmpty) {
      try {
        final dynamic decoded = json.decode(value);
        return _asMap(decoded);
      } catch (_) {
        return <String, dynamic>{};
      }
    }
    return <String, dynamic>{};
  }

  List<dynamic> _asList(dynamic value) {
    if (value is List<dynamic>) {
      return value;
    }
    if (value is List) {
      return List<dynamic>.from(value);
    }
    return <dynamic>[];
  }

  List<dynamic> _mezclarJugadoresPayload(
      dynamic activosRaw, dynamic esperaRaw) {
    final activos = _asList(activosRaw);
    final espera = _asList(esperaRaw);
    if (espera.isEmpty) {
      return activos;
    }

    final combinados = <dynamic>[...activos];
    final idsExistentes = <String>{};
    for (final item in activos) {
      final jugador = _asMap(item);
      final id = jugador["id"]?.toString();
      if (id != null && id.isNotEmpty) {
        idsExistentes.add(id);
      }
    }

    for (final item in espera) {
      final jugador = _asMap(item);
      final id = jugador["id"]?.toString();
      if (id == null || id.isEmpty || !idsExistentes.contains(id)) {
        combinados.add(item);
        if (id != null && id.isNotEmpty) {
          idsExistentes.add(id);
        }
      }
    }
    return combinados;
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? "") ?? 0;
  }

  int _boolToInt(dynamic value) {
    if (value is bool) {
      return value ? 1 : 0;
    }
    if (value is num) {
      return value != 0 ? 1 : 0;
    }
    final text = value?.toString().toLowerCase();
    return text == "1" || text == "true" ? 1 : 0;
  }

  int _mapearNroRonda(dynamic rondaActual) {
    final ronda = rondaActual?.toString().toLowerCase() ?? "";
    switch (ronda) {
      case "preflop":
        return 1;
      case "flop":
        return 2;
      case "turn":
        return 3;
      case "river":
        return 4;
      default:
        return _toInt(rondaActual);
    }
  }

  obtenerApuestaMayor() async {
    int apuestaMayor = 0;
    for (var jugador in jugadores) {
      int apuesta = int.parse(jugador.detalle!.first.apuesta);
      print("este es el apuesta del jugador: $apuesta");
      if (apuesta > apuestaMayor) {
        apuestaMayor = apuesta;
      }
    }
    Get.find<HomeVerticalController>().apuestaMayor = apuestaMayor;
    update(["juego"]);
  }

  conectarCanal(String nameChannel) async {
    if (pusher.connectionState == "DISCONNECTED") {
      await iniciarPusher();
    }
    print("se ejecuta conectarCanal");
    print(nameChannel);

    PusherChannel? canal = pusher.getChannel(nameChannel);

    print("ESTE ES EL ESTADO DE los canales ${pusher.channels}");
    if (canal?.channelName != nameChannel) {
      print("se ejecuta subscribe");
      await pusher.subscribe(channelName: nameChannel);
    }
  }

  asignarSilla(Jugador jugador, String silla, Rx<Jugador> jugadorLocal) {
    switch (silla) {
      case "1":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador1 = jugador.obs;
        jugador1!.refresh();
        break;
      case "2":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador2 = jugador.obs;
        jugador2!.refresh();

        break;
      case "3":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador3 = jugador.obs;
        jugador3!.refresh();
        break;
      case "4":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador4 = jugador.obs;
        jugador4!.refresh();
        break;
      case "5":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador5 = jugador.obs;
        jugador5!.refresh();

        break;
      case "6":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador6 = jugador.obs;
        jugador6!.refresh();

        break;
      case "7":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador7 = jugador.obs;
        jugador7!.refresh();

        break;
      case "8":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador8 = jugador.obs;
        jugador8!.refresh();

        break;

      case "9":
        if (jugador.id == jugadorLocal.value.id) {
          jugadorLocal = jugador.obs;
          print("es el jugador $silla----- ${jugadorLocal.value.name}");
        }
        jugador9 = jugador.obs;
        jugador9!.refresh();
        break;
    }
  }

  asignarJugadores() async {
    String? usuario = await _storage.read(key: "jugador");
    Jugador jugador = Jugador.fromJson(json.decode(usuario!));
    print(jugador);
    jugadorLocal = jugador.obs;
    print(jugadorLocal!.value.name);

    if (jugadores.isEmpty) {
      _limpiarSillas();
      update(["mesaVerde", "mesaGeneral"]);
      return;
    }

    final local = jugadores
        .where((element) => element.id == jugadorLocal!.value.id)
        .toList();
    if (local.isEmpty) {
      print(
          "[jugadores][local_not_found] local_id=${jugadorLocal!.value.id} jugadores=${jugadores.map((e) => e.id).toList()}");
      _limpiarSillas();
      for (var jugador in jugadores) {
        final silla = jugador.detalle?.first.posicionJugadorEnSilla ?? "0";
        asignarSilla(jugador, silla, jugadorLocal!);
      }
      return;
    }

    jugadorLocal = local.first.obs;
    int posicionSilla =
        int.parse(jugadorLocal!.value.detalle!.first.posicionJugadorEnSilla);
    jugadores =
        await ordenarSegunUsuario(jugadores, posicionSilla, jugadorLocal!);
    _limpiarSillas();

    for (var jugador in jugadores) {
      int silla = int.parse(jugador.detalle!.first.posicionJugadorEnSilla);
      if (silla > posicionSilla) {
        silla = silla - posicionSilla;
      } else {
        silla = 9 - (posicionSilla - silla);
      }
      asignarSilla(jugador, silla.toString(), jugadorLocal!);
    }
  }

  void _limpiarSillas() {
    jugador1 = null;
    jugador2 = null;
    jugador3 = null;
    jugador4 = null;
    jugador5 = null;
    jugador6 = null;
    jugador7 = null;
    jugador8 = null;
    jugador9 = null;
  }

  Future<List<Jugador>> ordenarSegunUsuario(List<Jugador> jugadores,
      int posicionSilla, Rx<Jugador> jugadorLocal) async {
    List<Jugador> menorQueOrdenados =
        numerosMenoresQueOrdenados(jugadores, posicionSilla);
    List<Jugador> mayorQueOrdenados =
        numerosMayoresQueOrdenados(jugadores, posicionSilla);
    List<Jugador> jugadoresOrdenados = [
      ...mayorQueOrdenados,
      jugadorLocal.value,
      ...menorQueOrdenados
    ];

    return jugadoresOrdenados;
  }

  List<Jugador> numerosMenoresQueOrdenados(
      List<Jugador> jugadores, int numero) {
    List<Jugador> menores = jugadores
        .where(
            (n) => int.parse(n.detalle!.first.posicionJugadorEnSilla) < numero)
        .toList();
    menores.sort();
    return menores;
  }

  List<Jugador> numerosMayoresQueOrdenados(
      List<Jugador> jugadores, int numero) {
    List<Jugador> mayores = jugadores
        .where(
            (n) => int.parse(n.detalle!.first.posicionJugadorEnSilla) > numero)
        .toList();
    mayores.sort();
    return mayores;
  }
}
