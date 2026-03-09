import 'package:com.dima.digixpoker/app/modules/splash/splash_binding.dart';
import 'package:com.dima.digixpoker/app/modules/splash/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/utils/dependency_injection.dart';

void main() async {
  DependencyInjection.init();
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
          [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown])
      .then((value) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DigixPoker',
      debugShowCheckedModeBanner: false,
      key: const Key('mykey'),
      home: const SplashPage(),
      initialBinding: SplashBinding(),
      getPages: AppPages.pages,
      //theme: theme(),
    );
  }
}
