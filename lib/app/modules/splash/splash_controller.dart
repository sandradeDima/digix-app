import 'package:com.dima.digixpoker/app/data/models/RequestGenerico.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../data/repositories/home_repository.dart';
import '../../global_controller/pusher_controller.dart';
import '../../routes/app_routes.dart';

class SplashController extends GetxController {
  final pusherController = Get.find<PusherController>();
  final homeRepository = Get.find<HomeRepository>();
  final _storage = Get.find<FlutterSecureStorage>();
  bool cargandodatos = false;

  @override
  void onInit() async {
    cargandodatos = true;
    update(["splash"]);
    try {
      await verificarDatos();
    } catch (e, st) {
      print('[SplashController] verificarDatos failed: $e');
      print(st);
      Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
    }
    cargandodatos = false;
    update(["splash"]);
    super.onInit();
  }

  bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == "true" ||
          normalized == "1" ||
          normalized == "si" ||
          normalized == "yes";
    }
    return false;
  }

  verificarDatos() async {
    print('[SplashController] verificarDatos: start');
    String? usuario = await _storage.read(key: "jugador");
    String? vinculado = await _storage.read(key: "vinculacion");
    String? token = await _storage.read(key: "token");
    print("vinculado: ${vinculado}");
    print("jugador: ${usuario}");
    print("token: ${token}");
    print(
        '[SplashController] Storage read -> vinculado=$vinculado, jugador=$usuario, tokenIsNull=${token == null}');
    print(
        '[SplashController] Evaluating no-local-vinculacion path (code compares literal). vinculado=$vinculado');
    if (vinculado == null || vinculado == "false" || vinculado == "no") {
      print(
          '[SplashController] Calling homeRepository.verificarVinculacion() because no local flag.');
      RequestGenerico response = await homeRepository.verificarVinculacion();
      final bool serverVinculado = _asBool(response.data);
      print(
          '[SplashController] verificarVinculacion.data=${response.data} (no-local flag)');
      if (token != null && serverVinculado) {
        await _storage.write(key: "token", value: token);
        print(
            '[SplashController] Vinculado OK and token present -> navigating to HOME_VERTICAL_AGENT');
        Get.offAllNamed(AppRoutes.HOME_VERTICAL_AGENT);
        return;
      } else if (serverVinculado && token == null) {
        await _storage.write(key: "token", value: token);
        print(
            '[SplashController] Vinculado OK but no token -> navigating to LOGIN');
        Get.offAllNamed(AppRoutes.LOGIN);
        return;
      } else {
        print(
            '[SplashController] No vinculado (server) -> navigating to VINCULAR_DISPOSITIVO');
        Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
        return;
      }
    } else if (vinculado == "true" || vinculado == "si") {
      //verify it is vinculated
      print(
          '[SplashController] Local vinculado==true -> verifying with server');
      RequestGenerico response = await homeRepository.verificarVinculacion();
      final bool serverVinculado = _asBool(response.data);
      print(
          '[SplashController] verificarVinculacion.data=${response.data} (local true)');
      if (serverVinculado) {
        //check if it has a token
        if (token != null) {
          print('[SplashController] Token present -> verifying token');
          bool responseToken = await homeRepository.verificarToken();
          print('[SplashController] verificarToken=$responseToken');
          if (responseToken) {
            print(
                '[SplashController] Token valid -> navigating to HOME_VERTICAL_AGENT');
            Get.offAllNamed(AppRoutes.HOME_VERTICAL_AGENT);
            return;
          } else {
            print(
                '[SplashController] Token invalid/expired -> navigating to LOGIN');
            Get.offAllNamed(AppRoutes.LOGIN);
            return;
          }
        } else {
          print('[SplashController] No token present -> navigating to LOGIN');
          Get.offAllNamed(AppRoutes.LOGIN);
          return;
        }
      } else {
        print(
            '[SplashController] Server says not vinculado -> navigating to VINCULAR_DISPOSITIVO');
        Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
        return;
      }
    } else if (vinculado == "false" || vinculado == "no") {
      Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
      return;
    }

    // if (usuario == null) {
    //   Get.offAllNamed(AppRoutes.LOGIN);
    //   return;
    // }
    // String codigoMesa = await getCodigoMesa();
    // print("codigoMesa: ${codigoMesa}");
    // RequestGenerico response = await homeRepository.emitirEventoMesaAgente(codigoMesa);

    // Get.offAllNamed(AppRoutes.HOME_VERTICAL_AGENT);
    //   } else {

    //     Get.offAllNamed(AppRoutes.VINCULAR_DISPOSITIVO);
    //   }
    //   return;
    // }

    // if (usuario == null) {
    //   Get.offAllNamed(AppRoutes.LOGIN);
    //   return;
    // }
    // String codigoMesa = await getCodigoMesa();
    // print("codigoMesa: ${codigoMesa}");
    // RequestGenerico response = await homeRepository.emitirEventoMesaAgente(codigoMesa);

    // Get.offAllNamed(AppRoutes.HOME_VERTICAL_AGENT);
  }

  Future<String> getCodigoMesa() async {
    return await _storage.read(key: "codigoMesa") ?? "no-mesa";
  }
}
