import 'package:com.dima.digixpoker/app/modules/home_vertical/home_vertical_controller.dart';
import 'package:get/get.dart';

class HomeVerticalBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => HomeVerticalController());
  }

}