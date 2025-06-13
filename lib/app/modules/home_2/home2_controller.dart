import 'dart:async';

// import 'package:flip_widget/flip_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import 'dart:math' as math;
class Home2Controller extends GetxController {


  double duracion = 40;
  double start = 10;
  bool turno = false;

  bool mostrar = false;
  bool mostrarFichas = true;
  String posInicial="0";
  int  contador = 0;

  ///para el tema de las fichas
   int apuesta =120;
   int totalFichas = 500;
   int miApuesta =0;
   String botonDespachar ="PASAR";


  @override
  void onInit() {
    super.onInit();
  }


  void sumarFicha(int valor){

    if((miApuesta+valor)<= totalFichas){
      miApuesta = miApuesta+valor;

      if(miApuesta>apuesta){
        botonDespachar="SUBIR";
      }

      if(miApuesta==apuesta){
        botonDespachar="IGUALAR";
      }

      if(miApuesta==totalFichas){
        botonDespachar="ALL IN";
      }
      update(["home2"]);
    }

  }

  void igualar(){
    int aux = totalFichas;
    if(aux>=apuesta){
      aux = totalFichas-apuesta;
      miApuesta=apuesta;
    }
    botonDespachar= "IGUALAR";
    update(["home2"]);

  }

  void limpiar(){

    miApuesta = 0;
    botonDespachar= "PASAR";
    update(["home2"]);
  }



  void pasarTurno(){
    turno=false;
    miApuesta=0;
    update(["home2"]);
  }
  void startTimer() {

    turno=true;
    start=duracion;
    contador=0;
    update(["home2"]);
    const oneSec = Duration(seconds: 1);
     Timer.periodic( oneSec,
          (Timer timer) {
            if (start < 1) {
              turno = false;
              timer.cancel();
              update(["home2"]);
            } else {
              start = start - 1;
              contador=contador+1;
              update(["home2"]);
            }
          }


    );
  }




}