import 'package:com.dima.digixpoker/app/modules/vincular_dispositivo/vincular_dispositivo_controller.dart';
import 'package:get/get.dart';

class VincularDispositivoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VincularDispositivoController>(
      () => VincularDispositivoController(),
    );
  }
}