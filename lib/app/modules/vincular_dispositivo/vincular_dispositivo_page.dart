import 'package:com.dima.digixpoker/app/modules/vincular_dispositivo/vincular_dispositivo_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VincularDispositivoPage extends StatelessWidget {
  const VincularDispositivoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<VincularDispositivoController>(
        id: "vinculacion-dispositivo",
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
                          const Center(child: Text("VINCULAR DISPOSITIVO", style: TextStyle
                            (color: Colors.black54, fontSize: 30, fontWeight: FontWeight.bold), textAlign: TextAlign.center,),),
                          const SizedBox(height: 20,),
                          TextField(
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              filled: true,
                              hintText: "Código",
                              hintStyle: TextStyle(color: Colors.grey),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white)
                              ),
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: Colors.white)
                              ),
                              fillColor: Colors.black12,
                            ),
                            onChanged: _.onCodigoChange,
                            maxLength: 6,
                          ),
                          const SizedBox(height: 20,),


                          if(_.cargandoDatos.isTrue)
                            const CircularProgressIndicator(color: Colors.black,)
                          else
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  fixedSize: const Size(400,70),
                                  backgroundColor:(_.completed.isTrue)? Colors.black.withOpacity(.9):Colors.black.withOpacity(.3),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)
                                  ),
                                  textStyle: const TextStyle(fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                onPressed: (){
                                  FocusScope.of(context).requestFocus(new FocusNode());
                                  _.vincularDispositivo();
                                },
                                child: const Text("Vincular", style: TextStyle(fontSize: 20,
                                    fontWeight: FontWeight.bold,color:
                                    Colors.white),)),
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
