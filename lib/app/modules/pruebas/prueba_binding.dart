import 'package:com.dima.digixpoker/app/modules/pruebas/prueba_controller.dart';
import 'package:get/get.dart';

class PruebaBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PruebaController>(() => PruebaController());
  }
}