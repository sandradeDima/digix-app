import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../data/models/Carta.dart';
import '../../data/models/RequestCartas.dart';
import '../../data/repositories/home_repository.dart';
import '../../global_controller/pusher_controller.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {

  final pusherController = Get.find<PusherController>();
  final _storage = Get.find<FlutterSecureStorage>();
  List<Carta> cartas = [];

  bool cargandodatos = false;

  @override
  void onInit() async {
    cargandodatos = true;
    update(["splash"]);
    await verificarDatos();
    cargandodatos = false;
    update(["splash"]);
    super.onInit();
  }

  verificarDatos() async {
    String? usuario = await _storage.read(key: "jugador");
    String? vinculado = await _storage.read(key: "vinculacion");

    if(vinculado==null){
      Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
      return;
    }

    if (usuario == null){
      Get.offAllNamed(AppRoutes.LOGIN);
      return;
    }

    Get.offAllNamed(AppRoutes.HOME_VERTICAL);
    }




  Future<String> getCodigoMesa() async{

    return  await _storage.read(key: "codigoMesa")?? "no-mesa";

  }
  }

