import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'login_controller.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      id: "login",
        builder:(_) => Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height:MediaQuery.of(context).size.height,
                  child: Image.asset('assets/images/fondo_login.png',fit: BoxFit
                      .cover,),
                ),

                SingleChildScrollView(
                  child: Center(
                    heightFactor: 1.2,
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.9),
                          borderRadius: BorderRadius.circular(10)
                      ),
                      padding: const EdgeInsets.all(20),
                      width: 400,
                      height: MediaQuery.of(context).size.height*0.8,
                      child:  Obx(() => Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset("assets/images/isotipo.png"),
                          const SizedBox( height: 20,),
                          const Center(child: Text("INGRESO", style: TextStyle
                            (color: Colors.black54, fontSize: 35, fontWeight:
                          FontWeight.bold)),),
                          const SizedBox(height: 20,),
                          TextField(
                            keyboardType: TextInputType.text,
                            decoration: const InputDecoration(
                              filled: true,
                              hintText: "Usuario",
                              hintStyle: TextStyle(color: Colors.grey),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white)
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white)
                              ),
                              fillColor: Colors.black12,
                            ),
                            onChanged: _.onUserChanged,
                          ),
                          const SizedBox(height: 20,),
                          TextField(

                            keyboardType: TextInputType.text,
                            decoration: const InputDecoration(
                              filled: true,
                              hintText: "Contraseña",
                              hintStyle: TextStyle(color: Colors.grey),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white)
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white)
                              ),
                              fillColor: Colors.black12,
                            ),
                            onChanged: _.onPasswordChanged,
                            obscureText: true,
                            obscuringCharacter: "*",
                          ),
                          const SizedBox(height: 20,),

                          if(_.cargandoDatos.isTrue)
                            const CircularProgressIndicator(color: Colors.black,)
                          else
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  fixedSize: const Size(400,70),
                                  backgroundColor:(_.datosOk.isTrue)? Colors.black.withOpacity(.9):Colors.black.withOpacity(.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)
                                  ),
                                  textStyle: const TextStyle(fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                onPressed: _.ingresar,
                                child: const Text("Ingresar", style: TextStyle(fontSize: 20,
                                    fontWeight: FontWeight.bold,color:
                                    Colors.white),)),
                            const SizedBox(height: 20,),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                fixedSize: const Size(400,70),
                                backgroundColor: Colors.black.withOpacity(.9),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)
                                ),
                                textStyle: const TextStyle(fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                              onPressed: () {
                                _.desvincularDispositivo();
                              },
                              child: const Text("Desvincular Dispositivo", style: TextStyle(fontSize: 20,
                                  fontWeight: FontWeight.bold,color:
                                  Colors.white),),
                            ),
                        ],
                      ),)
                    ),
                  ),
                )
              ],
            ),
          ),
        )
    );
  }
}