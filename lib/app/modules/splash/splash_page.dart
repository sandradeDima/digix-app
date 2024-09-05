

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'splash_controller.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
        builder:(_) =>   Scaffold(
          body: Stack(
            children: [
              const Image(
                image: AssetImage('assets/images/splash.png'),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Center(
                    child: Image(
                      image: AssetImage('assets/images/logo_blanco.png'),
                      width: 160,
                    ),
                  ),
                  SizedBox(height: 20,),

                  if(_.cargandodatos)
                  const SizedBox(
                    width: 200,
                    child: Center(
                      child: LinearProgressIndicator(
                        color: Colors.white,
                        backgroundColor: Colors.black,)
                      ),
                  ),
                ],
              )

            ],
          ),
        )
    );
  }
}