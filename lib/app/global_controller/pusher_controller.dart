
import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestInfoMesa.dart';
import 'package:com.dima.digixpoker/app/modules/home_vertical/home_vertical_controller.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../utils/constants.dart';

class PusherController  extends GetxController{

  final PusherChannelsFlutter pusher = Get.find<PusherChannelsFlutter>();
  final _storage = Get.find<FlutterSecureStorage>();
  Jugador? jugador1;
  Jugador? jugador2;
  Jugador? jugador3;
  Jugador? jugador4;
  Jugador? jugador5;
  Jugador? jugador6;
  Jugador? jugador7;
  Jugador? jugador8;
  List<Jugador> jugadores = [];

  iniciarPusher() async{
    if(pusher.connectionState=="DISCONNECTED"){
      await pusher.init(
        apiKey: PUSHER_APP_KEY,
        cluster: PUSHER_APP_CLUSTER,
        onEvent: onEvent,
      );
    }
    await pusher.connect();
  }


  void onEvent(PusherEvent event) async {
    Map<String, dynamic> response = json.decode(event.data);
    print(response["detalles"]);
    jugadores = List<Jugador>.from(response["detalles"].map((x) => Jugador.fromMap(x)));
    await asignarJugadores();
    print(jugadores.toString());
    print([jugador1, jugador2, jugador3, jugador4, jugador5, jugador6, jugador7, jugador8]);
    update(["mesaGeneral"]);
  }

  conectarCanal(String nameChannel) async {
    if(pusher.connectionState == "DISCONNECTED"){
     await iniciarPusher();
    }

      PusherChannel? canal =  pusher.getChannel(nameChannel);

      print("ESTE ES EL ESTADO DE los canales ${pusher.channels}");
      if(canal==null){
       await pusher.subscribe(channelName: nameChannel);
      }


  }

  asignarSilla(Jugador jugador, String silla){
    switch (silla) {
      case "1":
        jugador1 = jugador;
        break;
      case "2":
        jugador2 = jugador;
        break;
      case "3":
        jugador3 = jugador;
        break;
      case "4":
        jugador4 = jugador;
        break;
      case "5":
        jugador5 = jugador;
        break;
      case "6":
        jugador6 = jugador;
        break;
      case "7":
        jugador7 = jugador;
        break;
      case "8":
        jugador8 = jugador;
        break;
    }

  }
  asignarJugadores() async{
    String? usuario = await _storage.read(key: "jugador");
    Jugador jugador = Jugador.fromJson(json.decode(usuario!));
    int posicionSilla = int.parse(jugadores.firstWhereOrNull((element) => element.id == jugador.id)!.detalle!.first.posicionJugadorEnSilla);
    jugadores= await ordenarSegunUsuario(jugadores);

    for (var jugador in jugadores) {
      int silla = int.parse(jugador.detalle!.first.posicionJugadorEnSilla);
      if(silla> posicionSilla){
        silla = silla - posicionSilla;
      }else{
        silla = 9- (posicionSilla - silla);
      }
      asignarSilla(jugador, silla.toString());
    }

  }

 Future<List<Jugador>> ordenarSegunUsuario(List<Jugador> jugadores) async{
    String? usuario = await _storage.read(key: "jugador");
    Jugador jugador = Jugador.fromJson(json.decode(usuario!));
    int posicionSilla = int.parse(jugadores.firstWhereOrNull((element) => element.id == jugador.id)!.detalle!.first.posicionJugadorEnSilla);

    List<Jugador> menorQueOrdenados = numerosMenoresQueOrdenados(jugadores, posicionSilla);
    List<Jugador> mayorQueOrdenados = numerosMayoresQueOrdenados(jugadores, posicionSilla);
    List<Jugador> jugadoresOrdenados = [...mayorQueOrdenados,...menorQueOrdenados];

    return jugadoresOrdenados;

  }

  List<Jugador> numerosMenoresQueOrdenados(List<Jugador> jugadores, int numero) {
    List<Jugador> menores = jugadores.where((n) => int.parse(n.detalle!.first.posicionJugadorEnSilla) < numero).toList();
    menores.sort();
    return menores;
  }

  List<Jugador> numerosMayoresQueOrdenados(List<Jugador> jugadores, int numero) {
    List<Jugador> mayores = jugadores.where((n) => int.parse(n.detalle!.first.posicionJugadorEnSilla) > numero).toList();
    mayores.sort();
    return mayores;
  }

}