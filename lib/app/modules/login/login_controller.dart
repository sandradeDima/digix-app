import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/RequestLogin.dart';
import 'package:com.dima.digixpoker/app/global_controller/pusher_controller.dart';
import 'package:com.dima.digixpoker/app/routes/app_routes.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../data/models/Jugador.dart';
import '../../data/repositories/home_repository.dart';
import '../../utils/constants.dart';

class LoginController extends GetxController {
  final pusherController = Get.find<PusherController>();

  final _repository = Get.find<HomeRepository>();
  final _storage = Get.find<FlutterSecureStorage>();
  var cargandoDatos = false.obs;
  var datosOk = false.obs;
  String user = "";
  String password = "";
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  ingresar() async {
    if (datosOk.isTrue) {
      cargandoDatos.value = true;
      try {
        update(["login"]);
        final RequestLogin response =
            await _repository.iniciarSesion(user, password);

        Jugador jugador = response.jugador;
        await _storage.write(key: "jugador", value: json.encode(jugador));
        await _storage.write(key: "token", value: json.encode(response.token));

        //pusherController.usuario= usuarioId;
        Get.offAllNamed(AppRoutes.HOME_VERTICAL);
        cargandoDatos.value = false;
        print("login controller");
        update(["login"]);
      } on DioException catch (e) {
        print(e);
        cargandoDatos.value = false;
        mostrarMensaje(
            "Error al iniciar sesión", "Usuario o contraseña incorrectos");
        Future.delayed(const Duration(seconds: 3), () {
          Get.back();
        });
      } catch (e) {
        print(e.toString() ?? "error desconocido");
        cargandoDatos.value = false;
        mostrarMensaje("Error al iniciar sesión", "Error desconocido");
        Future.delayed(const Duration(seconds: 3), () {
          Get.back();
        });
      }
    }
  }

  mostrarMensaje(String titulo, String mensaje) {
    Get.snackbar(titulo, mensaje,
        backgroundColor: Colors.black54,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        snackPosition: SnackPosition.BOTTOM);
  }

  verificarDatosOk() {
    if (user.isNotEmpty && password.length > 5) {
      datosOk.value = true;
    } else {
      datosOk.value = false;
    }
  }

  onUserChanged(String value) {
    user = value;
    verificarDatosOk();
  }

  onPasswordChanged(String value) {
    password = value;
    verificarDatosOk();
  }

  Future<String> getCodigoMesa() async {
    return await _storage.read(key: "codigoMesa") ?? "no-mesa";
  }
}
