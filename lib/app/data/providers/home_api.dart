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
    String codigoDispositivo = androidInfo.id;
    try {
      final Response response = await _dio.post('/login', data: {
        "usuario": userName,
        "password": password,
        "codigo_dispositivo": codigoDispositivo,
      });
      print("response iniciar sesion: ${response.data}");
      return RequestLogin.fromJson(response.data);
    } on DioException catch (e) {
      print("error al iniciar sesion dio");
      print(e);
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
    //add a 1 to the id
    String codigoDispositivo = androidInfo.id;
    print("codigoDispositivo: $codigoDispositivo");
    try {
      print("vincularDispositivo4");
      final Response response = await _dio.post('/vincular_dispositivo', data: {
        "code": codigo,
        "code_device": codigoDispositivo,
      });
      print("vincularDispositivo5");
      print("response.data: ${response}");
      return RequestVincularDispositivo.fromJson(response.data);
    } on DioException catch (e) {
      print("error al vincular dispositivo dio");
      print(e);
    } catch (e) {
      print("error al vincular dispositivo catch");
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
      print("codigoMesa: $codigoMesa");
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

  Future<RequestGenerico> verificarVinculacion() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      final Response response =
          await _dio.post('/verificar_vinculacion', data: {
        'codigo_dispositivo': androidInfo.id,
      });
      return RequestGenerico.fromJson(response.data);
    } on DioException catch (e) {
      print(e);
      RequestGenerico requestGenerico = RequestGenerico(
        status: 'error',
        code: '500',
        message: 'Error al verificar vinculacion',
      );
      return requestGenerico;
    }
  }

  Future<RequestGenerico> emitirEventoMesaAgente(String codigoMesa) async {
    try {
      String? token = await _storage.read(key: "token");
      // if(token != null && token.trim().startsWith('{')){

      // }
      // var tokenf = json.decode(token!);
      _dio.options.headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
      print("codigo_mesa emitir evento mesa agente: $codigoMesa");
      final Response response =
          await _dio.post('/emitir_evento_mesa_agente', data: {
        'mesa_id': codigoMesa,
      });
      print("response emitir evento mesa agente: ${response.data}");
      return RequestGenerico.fromJson(response.data);
    } on DioException catch (e) {
      print(e);
      RequestGenerico requestGenerico = RequestGenerico(
        status: 'error',
        code: '500',
        message: 'Error al emitir evento mesa agente ' + e.toString(),
      );
      return requestGenerico;
    } catch (e) {
      print(e);
      RequestGenerico requestGenerico = RequestGenerico(
        status: 'error',
        code: '500',
        message: 'Error al emitir evento mesa agente',
      );
      return requestGenerico;
    }
  }

  Future<bool> verificarToken() async {
    String? token = await _storage.read(key: "token");
    print("token: $token");
    // var tokenf = json.decode(token!);
    _dio.options.headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
    try {
      final Response response = await _dio.get('/verificarToken');
      //if the response is a code 400 or 500 return false
      if (response.statusCode == 400 || response.statusCode == 500) {
        return false;
      }
      return true;
    } on DioException catch (e) {
      print(e);
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }
}
