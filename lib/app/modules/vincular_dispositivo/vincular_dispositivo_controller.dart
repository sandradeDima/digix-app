import 'package:com.dima.digixpoker/app/data/models/RequestVincularDispositivo.dart';
import 'package:com.dima.digixpoker/app/data/repositories/home_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide Response;

import '../../routes/app_routes.dart';

class VincularDispositivoController extends GetxController {


  final _storage = Get.find<FlutterSecureStorage>();
  final repository = Get.find<HomeRepository>();
  String codigo="";
  var cargandoDatos=false.obs;
  var completed = false.obs;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }



  void vincularDispositivo() async{
    try{
    print("vincularDispositivo2");
    cargandoDatos.value=true;
    if(completed.isTrue){
    RequestVincularDispositivo? response = await repository.vincularDispositivo(codigo);
    print("response?.status: ${response?.status}");
    if(response?.status=="success"){
      Get.snackbar("Vinculación exitosa", response!.message,backgroundColor: Colors.black54,colorText: Colors.white,duration: const Duration(seconds: 5),
          snackPosition: SnackPosition.BOTTOM);
      await _storage.write(key: "vinculacion", value: "si");
      await _storage.write(key: "codigoMesa", value: response.codigoMesa);
      await _storage.write(key: "mesa_id", value: response.codigoMesa?.split('-').last);
      Get.offAllNamed(AppRoutes.LOGIN);

    }else{
      print("error al vincular dispositivo else");
      print(response ?? "no response");
      Get.snackbar("Error", response!.message,backgroundColor: Colors.black54,colorText: Colors.white,duration: const Duration(seconds: 5),
          snackPosition: SnackPosition.BOTTOM);
    }

    cargandoDatos.value=false;
    }
    }catch(e){
      cargandoDatos.value=false;
      Get.snackbar("Error", "Error al vincular dispositivo",backgroundColor: Colors.black54,colorText: Colors.white,duration: const Duration(seconds: 5),
          snackPosition: SnackPosition.BOTTOM);
      print("error al vincular dispositivo catch");
      print(e);
    }
  }

  onCodigoChange(String value){
    codigo=value;
    if(value.length==6){
      completed.value=true;
    }else{
      completed.value=false;
    }
  }
}