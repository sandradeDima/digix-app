
import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/RequestLogin.dart';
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
    final Response response = await  _dio.post(
      '/login',
      data: {
        "usuario": userName,
        "password": password,
        "codigo_dispositivo":androidInfo.id,
      }
    );
    print("aqui el log del login//////////////////////////////////////");
    print(response);
    return RequestLogin.fromJson(response.data);
  }

  Future<RequestVincularDispositivo?> vincularDispositivo(String codigo) async {
    _dio.options.headers={'Accept': 'application/json', 'Authorization': 'No Auth',};
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

    try{
      final Response response = await _dio.post(
          '/vincular_dispositivo',
          data: {
            "code": codigo,
            "code_device": androidInfo.id,
          }
      );
      return RequestVincularDispositivo.fromJson(response.data);
    }on DioException catch(e){
        print(e.response!.data);
    }



  }

  Future<RequestInfoMesa?> getInfoMesa() async {

    try{
      String? token = await _storage.read(key: "token");
      var tokenf= json.decode(token!);
      _dio.options.headers={'Accept': 'application/json', 'Authorization': 'Bearer $tokenf',};
      String codigoMesa = await getCodigoMesa();
      final Response response = await _dio.post(
          '/get_info_mesa', data: {
        "codigo_mesa": codigoMesa
      }
      );

      print("este es el log directo del consumo del endpoint de la mesa");
      print(response);
      return RequestInfoMesa.fromJson(response.data);
    }
    on DioException catch(e){
      print("este es el print del  error");
      print(e.response!.data);
    }

  }


  Future<String> getCodigoMesa() async{

    return  await _storage.read(key: "codigoMesa")?? "no-mesa";

  }
}
