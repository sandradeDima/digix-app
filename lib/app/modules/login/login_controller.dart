import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/RequestLogin.dart';
import 'package:com.dima.digixpoker/app/routes/app_routes.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../data/models/Jugador.dart';
import '../../data/repositories/home_repository.dart';

class LoginController extends GetxController {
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

  desvincularDispositivo() async {
    try {
      //clean all storage
      await _storage.deleteAll();
      Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
    } catch (e) {
      print(e.toString());
    }
  }

  mostrarMensaje(String titulo, String mensaje) {
    Get.snackbar(titulo, mensaje,
        backgroundColor: Colors.black54,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        snackPosition: SnackPosition.BOTTOM);
  }

  ingresar() async {
    if (datosOk.isTrue) {
      cargandoDatos.value = true;
      try {
        update(["login"]);
        final RequestLogin response =
            await _repository.iniciarSesion(user, password);
        print("response iniciar sesion controller: ${response}");
        Jugador jugador = response.jugador;
        await _storage.write(key: "jugador", value: jugador.id.toString());
        await _storage.write(
            key: "jugador_data", value: json.encode(jugador.toMap()));
        await _storage.write(key: "token", value: response.token);
        print("llega despues de los await del storage");
        Get.offAllNamed(AppRoutes.HOME_VERTICAL_AGENT);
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
        print(e.toString());
        cargandoDatos.value = false;
        mostrarMensaje("Error al iniciar sesión", "Error desconocido");
        Future.delayed(const Duration(seconds: 3), () {
          Get.back();
        });
      }
    }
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
