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
      if (ronda_finalizada.value == true) {
        ronda_finalizada.value = false;
        update(["juego"]);
      }
      // print(
      // "este es el evento actualizar-juego desde el pusher /////////////////////////////////////////////////////////////////////////");
      Map<String, dynamic> response = json.decode(event.data);
      print("este es el response");
      debugPrint(jsonEncode(response), wrapWidth: 1024);
      //actualizando el estado de la partida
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
      //actualizando el listado de jugadores
      jugadores = List<Jugador>.from(
          response["jugadores"].map((x) => Jugador.fromMap(x)));
      print("este es el listado de jugadores: ${jugadores.toString()}");
      await Get.find<HomeVerticalController>().determinarTotales();
      await obtenerApuestaMayor();
      await asignarJugadores();
      jugadorLocal!.refresh();
      print("este es el jugador local: ${jugadorLocal!.value.toString()}");
      print("este es el detalle del jugador local: ${jugadorLocal!.value.detalle!.first.toString()}");
      print("este es el time banks restantes: ${jugadorLocal!.value.detalle!.first.time_banks_restantes}");
      if (jugadorLocal!.value.detalle!.first.time_banks_restantes != null) {
        print("este es el time banks restantes: ${jugadorLocal!.value.detalle!.first.time_banks_restantes}");
        Get.find<HomeVerticalController>().timeBanksRestantes =
            jugadorLocal!.value.detalle!.first.time_banks_restantes ?? 0;
      }

      if (jugadorLocal!.value.detalle!.first.cartas!.isNotEmpty) {
        datosOk.value = true;
      }
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print("es el turno del jugador");
        if(esperando_dealer.value == false){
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
              pot['amount'],
              (pot['eligible_players'] as List<dynamic>)
                  .take(2)
                  .map((pl) => pl['profile_photo_path'] as String)
                  .toList(),
            ))
            .toList(),
      );
      update(["mesaVerde", "mesaGeneral", "pots"]);

      update(["mesaVerde", "mesaGeneral"]);

      print("este es el estado de la partida ${partida.estadoPartida}");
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
    if(event.eventName == "esperando-dealer"){
      print("llega al evento esperando-dealer");
      Map<String, dynamic> response = json.decode(event.data);
      print("response: $response");
      bool esperando_dealer = response["esperando-dealer"];
      if(esperando_dealer){
      if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
        print("es el turno del jugador al esperar al dealer");
        Get.find<HomeVerticalController>().pauseTimer();
      }
        this.esperando_dealer.value = true;
      }else{
        if (jugadorLocal!.value.detalle!.first.es_turno == "1") {
          print("es el turno del jugador al esperar al dealer");
          Get.find<HomeVerticalController>().startTimer();
        }
        this.esperando_dealer.value = false;
      }
      update(["juego"]);
    }
    if(event.eventName == "reiniciar-ronda"){
      print("llega al evento reiniciar-ronda");
      Map<String, dynamic> response = json.decode(event.data);
      print("response: $response");
      this.ronda_finalizada.value = false;
      this.esperando_dealer.value = false;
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


    if(event.eventName == "jugador-retirado"){
      print("llega al evento jugador-retirado");
      Map<String, dynamic> response = json.decode(event.data);
      String jugador_retirado = response["jugador_retirado"].toString();
      print("este es el jugador retirado: $jugador_retirado");
      
      if(jugador_retirado == jugadorLocal!.value.id){
        this.jugador_retirado.value = true;
        update(["juego"]);
      }
      if(jugador_retirado == "-1"){
        //limpia al reiniciar la ronda
        this.jugador_retirado.value = false;
        update(["juego"]);
      }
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

    jugadorLocal = (jugadores
        .firstWhere((element) => element.id == jugadorLocal!.value.id)).obs;
    int posicionSilla =
        int.parse(jugadorLocal!.value.detalle!.first.posicionJugadorEnSilla);
    jugadores =
        await ordenarSegunUsuario(jugadores, posicionSilla, jugadorLocal!);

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
