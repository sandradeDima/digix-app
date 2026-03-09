import 'package:get/get.dart';

import 'home_vertical_agent_controller.dart';

class HomeVerticalAgentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeVerticalAgentController());
  }
}
