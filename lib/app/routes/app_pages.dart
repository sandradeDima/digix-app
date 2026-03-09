import 'package:get/get.dart';

import '../utils/bindings.dart';
import '../utils/pages.dart';

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: '/home_2',
      page: () => const Home2Page(),
      binding: Home2Binding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: '/splash',
      page: () => const SplashPage(),
      binding: SplashBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: '/vincular_dispositivo',
      page: () => const VincularDispositivoPage(),
      binding: VincularDispositivoBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: '/home_vertical',
      page: () => const HomeVerticalPage(),
      binding: HomeVerticalBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: '/home_vertical_agent',
      page: () => const HomeVerticalAgentPage(),
      binding: HomeVerticalAgentBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: '/login',
      page: () => const LoginPage(),
      binding: LoginBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: '/prueba',
      page: () => PruebaPage(),
      binding: PruebaBinding(),
      transition: Transition.downToUp,
    ),
  ];
}
