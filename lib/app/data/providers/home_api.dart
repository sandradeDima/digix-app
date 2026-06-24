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

  Future<String> _getCodigoDispositivo() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    try {
      if (GetPlatform.isAndroid) {
        final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        if (!androidInfo.isPhysicalDevice) {
          const key = "emulator_device_id";
          String? emuId = await _storage.read(key: key);
          if (emuId == null || emuId.isEmpty) {
            emuId =
                "emu-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 31)}";
            await _storage.write(key: key, value: emuId);
          }
          return emuId;
        }
        return androidInfo.id;
      }

      if (GetPlatform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        return iosInfo.identifierForVendor ?? iosInfo.utsname.machine;
      }
    } catch (e) {
      print("error al obtener codigo_dispositivo: $e");
    }

    return "unknown-device";
  }

  Future<RequestLogin> iniciarSesion(String userName, String password) async {
    String codigoDispositivo = await _getCodigoDispositivo();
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
      rethrow;
    }
  }

  Future<RequestVincularDispositivo?> vincularDispositivo(String codigo) async {
    print("vincularDispositivo3");
    _dio.options.headers = {
      'Accept': 'application/json',
      'Authorization': 'No Auth',
    };
    String codigoDispositivo = await _getCodigoDispositivo();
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

  Future<Requestapuesta> accion({
    required String mesa_id,
    required String partida_id,
    String? jugador_id,
    required String accion,
    String? monto,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final String? tokenf = await _readBearerToken();
      if (tokenf == null || tokenf.isEmpty) {
        return Requestapuesta(
          status: "error",
          code: 401,
          message: "Sesión no válida para ejecutar acción.",
        );
      }
      _dio.options.headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $tokenf',
      };

      final data = <String, dynamic>{
        "mesa_id": int.tryParse(mesa_id) ?? mesa_id,
        "partida_id": int.tryParse(partida_id) ?? partida_id,
        "accion": accion,
        "metadata": metadata ?? <String, dynamic>{},
      };

      if (jugador_id != null && jugador_id.isNotEmpty) {
        data["jugador_id"] = int.tryParse(jugador_id) ?? jugador_id;
      }

      if (monto != null && monto.trim().isNotEmpty) {
        data["monto"] = num.tryParse(monto.trim()) ?? monto;
      }

      // TODO(compat-rollout): temporary logging for unified /accion rollout verification.
      print("[compat-rollout][flutter][accion][request] $data");

      final Response response = await _dio.post('/accion', data: data);
      final body = _toMap(response.data);
      final bool success = body["success"] == true ||
          (body["status"]?.toString().toLowerCase() == "success");
      final int code = _toInt(body["code"]) ?? response.statusCode ?? 200;
      final String message = body["message"]?.toString() ??
          (success
              ? "Acción procesada correctamente."
              : "Error al ejecutar acción.");

      // TODO(compat-rollout): temporary logging for unified /accion rollout verification.
      print(
          "[compat-rollout][flutter][accion][response] success=$success code=$code accion=$accion");

      return Requestapuesta(
        status: success ? "success" : "error",
        code: code,
        message: message,
      );
    } on DioException catch (e) {
      final body = _toMap(e.response?.data);
      // TODO(compat-rollout): temporary logging for unified /accion rollout verification.
      print(
          "[compat-rollout][flutter][accion][error] status=${e.response?.statusCode} message=${body["message"] ?? body["error"] ?? e.message}");
      return Requestapuesta(
        status: "error",
        code: e.response?.statusCode ?? _toInt(body["code"]) ?? 500,
        message: body["message"]?.toString() ??
            body["error"]?.toString() ??
            "Error al ejecutar acción",
      );
    } catch (e) {
      return Requestapuesta(
        status: "error",
        code: 500,
        message: "Error al ejecutar acción",
      );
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
      String codigoDispositivo = await _getCodigoDispositivo();
      final Response response =
          await _dio.post('/verificar_vinculacion', data: {
        'codigo_dispositivo': codigoDispositivo,
      });
      return RequestGenerico.fromJson(response.data);
    } on DioException catch (e) {
      print(e);
      RequestGenerico requestGenerico = RequestGenerico(
        status: 'error',
        code: '500',
        message: 'Error al verificar vinculacion',
        data: false,
      );
      return requestGenerico;
    } catch (e) {
      print(e);
      RequestGenerico requestGenerico = RequestGenerico(
        status: 'error',
        code: '500',
        message: 'Error al verificar vinculacion',
        data: false,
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

  Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    if (value is String && value.isNotEmpty) {
      try {
        final decoded = json.decode(value);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        return <String, dynamic>{};
      }
    }
    return <String, dynamic>{};
  }

  int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? "");
  }

  Future<String?> _readBearerToken() async {
    final String? token = await _storage.read(key: "token");
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      final dynamic decoded = json.decode(token);
      if (decoded is String && decoded.isNotEmpty) {
        return decoded;
      }
    } catch (_) {
      // Token can be stored as a raw string in legacy flows.
    }
    return token;
  }
}
