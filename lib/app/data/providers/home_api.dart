import 'dart:convert';
import 'dart:math';

import 'package:com.dima.digixpoker/app/data/models/RequestApuesta.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestGenerico.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestLogin.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestLogout.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestVincularDispositivo.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide Response;

import '../models/RequestInfoMesa.dart';

class HomeAPI {
  final Dio _dio = Get.find<Dio>();
  final _storage = Get.find<FlutterSecureStorage>();

  Future<RequestLogin> iniciarSesion(String userName, String password) async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    try {
      final Response response = await _dio.post('/login', data: {
        "usuario": userName,
        "password": password,
        "codigo_dispositivo": androidInfo.id,
      });
      print(response.data);
      return RequestLogin.fromJson(response.data);
    } on DioException catch (e) {
      print("------------------------- ${e}");
      return RequestLogin.fromJson(e.toString());
    }
  }

  Future<RequestVincularDispositivo?> vincularDispositivo(String codigo) async {
    print("vincularDispositivo3");
    _dio.options.headers = {
      'Accept': 'application/json',
      'Authorization': 'No Auth',
    };
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

    try {
      print("vincularDispositivo4");
      final Response response = await _dio.post('/vincular_dispositivo', data: {
        "code": codigo,
        "code_device": androidInfo.id,
      });
      print("vincularDispositivo5");
      print("response.data: ${response}");
      return RequestVincularDispositivo.fromJson(response.data);
    } on DioException catch (e) {
      print("error al vincular dispositivo dio");
      print(e);
    }
  }

  Future<RequestInfoMesa?> getInfoMesa() async {
    print('entro a la funcion de get info mesa');
    try {
      String? token = await _storage.read(key: "token");
      var tokenf = json.decode(token!);
      _dio.options.headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $tokenf',
      };
      String codigoMesa = await getCodigoMesa();
      final Response response =
          await _dio.post('/get_info_mesa', data: {"codigo_mesa": codigoMesa});

      // print("este es el log directo del consumo del endpoint de la mesa");
      // print(response);
      return RequestInfoMesa.fromJson(response.data);
    } on DioException catch (e) {
      print("este es el print del  error");
      print(e);
    }
  }

  Future<String> getCodigoMesa() async {
    return await _storage.read(key: "codigoMesa") ?? "no-mesa";
  }

  Future<Requestapuesta> apostar(
      valor_ficha, partida_id, ronda_id, accionJugador) async {
    try {
      String? token = await _storage.read(key: "token");
      var tokenf = json.decode(token!);
      _dio.options.headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $tokenf',
      };
      print("llega a la funcion de apostar");
      final Response response =
          await _dio.post('/guardar_apuestas_jugador', data: {
        "valor_ficha": valor_ficha,
        "partida_id": partida_id,
        // "ronda_id": ronda_id,
        "accion_jugador": accionJugador,
      });
      print("response: ${response}");
      return Requestapuesta.fromJson(response.toString());
    } on DioException catch (e) {
      print("error al apostar dio");
      print(e);
      Requestapuesta requestapuesta = Requestapuesta(
        status: "error",
        code: 500,
        message: "Error al apostar",
      );
      return requestapuesta;
    } catch (e) {
      print("error al apostar catch");
      print(e);
      Requestapuesta requestapuesta = Requestapuesta(
        status: "error",
        code: 500,
        message: "Error al apostar",
      );
      return requestapuesta;
    }
  }

  Future<RequestGenerico> usarTimeBank(String partida_id) async {
    try {
      String? token = await _storage.read(key: 'token');
      var tokenf = json.decode(token!);
      _dio.options.headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $tokenf',
      };
      final Response response = await _dio.post('/usar_time_bank', data: {
        'partida_id': partida_id,
      });
      print("response: ${response}");
      return RequestGenerico.fromJson(response.toString());
    } catch (e) {
      print(e);
      RequestGenerico requestGenerico = RequestGenerico(
        status: 'error',
        code: '500',
        message: 'Error al usar time bank',
      );
      return requestGenerico;
    }
  }

  Future<Requestlogout> logout() async {
    try {
      String? token = await _storage.read(key: "token");
      var tokenf = json.decode(token!);
      _dio.options.headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $tokenf',
      };
      print("Entra a la funcion de logout");
      final Response response = await _dio.post('/logout');
      print("este es el response del logout");
      print(response);
      try {
        return Requestlogout.fromJson(response.toString());
      } catch (e) {
        print("este es el error del logout");
        print(e);
        Requestlogout requestapuesta = Requestlogout(
          status: "error",
          code: 500,
          message: "Error al cerrar sesion",
        );
        return requestapuesta;
      }
    } on DioException catch (e) {
      Requestlogout requestapuesta = Requestlogout(
        status: "error",
        code: 500,
        message: "Error al cerrar sesion",
      );
      return requestapuesta;
    } catch (e) {
      Requestlogout requestapuesta = Requestlogout(
        status: "error",
        code: 500,
        message: "Error al cerrar sesion",
      );
      return requestapuesta;
    }
  }
}
