import 'package:com.dima.digixpoker/app/data/providers/home_api.dart';
import 'package:com.dima.digixpoker/app/data/repositories/home_repository.dart';
import 'package:com.dima.digixpoker/app/global_controller/pusher_controller.dart';
import 'package:com.dima.digixpoker/app/utils/constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class DependencyInjection {
  static Future<void> init() async {
    Get.put<Dio>(Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.plain,
      persistentConnection: true,
      headers: {'Accept': 'application/json'},
    )));

    final storage = Get.put<FlutterSecureStorage>(const FlutterSecureStorage());
    await storage.write(key: "jugador", value: "1");
    await storage.write(key: "codigoMesa", value: "mesa-1");
    Get.put<HomeAPI>(HomeAPI());
    Get.put<HomeRepository>(HomeRepository());
    PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();
    Get.put<PusherChannelsFlutter>(pusher);
    Get.put<PusherController>(PusherController());
  }
}
