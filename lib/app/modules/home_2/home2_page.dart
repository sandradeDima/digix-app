
import 'package:com.dima.digixpoker/app/modules/home_2/home2_controller.dart';
import 'package:com.dima.digixpoker/app/utils/constants.dart';
// import 'package:flip_widget/flip_widget.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:playing_cards/playing_cards.dart';
import 'dart:math' as math;



class Home2Page extends StatelessWidget {


  const Home2Page({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double anchoTotal = MediaQuery.of(context).size.width;
    print(anchoTotal);
    return GetBuilder<Home2Controller>(
        id: "home2",
        builder:(_) =>  Scaffold(

          body: SafeArea(child: Stack(
            children: [
          
          

              FondoFichas(),
              
              ////animacion turno
              Positioned(
                top: 140,
                child:(_.turno) ? AnimatedContainer(
                  height: 20,
                  duration: Duration(seconds: 1),
                  width: (_.turno)?(_.contador*anchoTotal)/_.duracion:0,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
                    color:(_.contador<_.duracion/2)?Colors.lightGreen:(_.contador>=_.duracion/2 && _.contador<_.duracion-3)?Colors.deepOrange:Colors.pink,
                  ),
                  child: Image.asset("assets/images/ficha_1.png",height: 20, width: 20,alignment: Alignment.bottomRight,),

                ):Container(
                  width: anchoTotal,
                  height: 20,
                  color: Colors.blueGrey,
                ),
              ),
              Positioned(
                top: 20,
                  left: 10,
                  child: GestureDetector(
                    onTap: (){
                      _.sumarFicha(5);
                    },
                      child: FichaValor(ruta: "assets/images/ficha_1.png", valor: "5", color: "n")
                  )
              ),
              Positioned(
                  top: 20,
                  left: 140,
                  child: GestureDetector(
                    onTap: (){
                      _.sumarFicha(10);
                    },
                      child: FichaValor(ruta: "assets/images/ficha_2.png", valor: "10", color: "b"))
              ),
              Positioned(
                  top: 20,
                  left: 270,
                  child: GestureDetector(
                    onTap: (){
                      _.sumarFicha(25);
                    },
                      child: FichaValor(ruta: "assets/images/ficha_3.png", valor: "25", color: "b"))
              ),
              Positioned(
                  top: 20,
                  left: 400,
                  child: GestureDetector(
                    onTap: (){
                      _.sumarFicha(50);
                    },
                      child: FichaValor(ruta: "assets/images/ficha_4.png", valor: "50", color: "n"))
              ),
              Positioned(
                  top: 20,
                  left: 530,
                  child: GestureDetector(
                    onTap: (){
                      _.sumarFicha(75);
                    },
                      child: FichaValor(ruta: "assets/images/ficha_5.png", valor: "75", color: "n"))
              ),
              Positioned(
                  top: 20,
                  left: 660,
                  child: GestureDetector(
                      onTap:(){
                        _.sumarFicha(100);
                      },
                      child: FichaValor(ruta: "assets/images/ficha_6.png", valor: "100", color: "b"))
              ),

              Positioned(
                  top: 40,
                  left: 830,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: (){
                          _.igualar();
                        },
                        child: Container(
                          child: Text("Igualar", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.lightGreen
                          ),
                          padding: EdgeInsets.all(6),
                        ),
                      ),
                      SizedBox(width: 10,),
                      Text("${_.miApuesta}", style: TextStyle(fontSize: 50, color: Colors.black, fontWeight: FontWeight.bold),),
                      SizedBox(width: 10,),
                      GestureDetector(
                        onTap: (){
                          _.limpiar();
                        },
                        child: Container(
                          child: Text("Limpiar", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.lightGreen
                          ),
                          padding: EdgeInsets.all(6),
                        ),
                      ),
                    ],
                  )
              ),

              Positioned(
                top: 160,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    color: Colors.black,
                    child: Text("Apuesta: ${_.apuesta}", style: TextStyle(color: Colors.white, fontSize: 20),),
                  )
              ),
              Positioned(
                right: 0,
                  top: 160,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    color: Colors.black,
                    child: Text("Total Fichas: ${_.totalFichas}", style: TextStyle(color: Colors.white, fontSize: 20),),
                  )
              ),

              //boton despachar apuesta

              if(_.turno)
              Positioned(
                  bottom: 10,
                  right: 100,
                  child: GestureDetector(
                    onTap: (){

                    },
                    child: Container(
                      width: 250,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.pink,
                        borderRadius: BorderRadius.circular(10)
                      ),
                      child: Text(_.botonDespachar, style: TextStyle(color: Colors.white, fontSize: 30,),textAlign: TextAlign.center,),
                    ),
                  )
              ),

              if(!_.turno)
              Container(
                width:  double.infinity,
                height: 160,
                color: Colors.grey.withOpacity(.6),
              ),

              CartasPrincipales(),
              DetectorDrag(),
              Positioned(
                bottom: 0,
                  child: GestureDetector(
                    onTap: (){
                      if(!_.turno){
                        _.startTimer();
                      }

                    },
                    child: Container(
                      color: Colors.blue,
                      child: Text("Simular Turno"),
                    ),
                  )
              ),


              if(_.mostrarFichas)
              Stack(
                children: [
                  Positioned(
                      bottom: 50,
                      left: 40,
                      child: FichaValor2(ruta: "assets/images/ficha_1_v.png")
                  ),
                  Positioned(
                      bottom: 60,
                      left: 40,
                      child: FichaValor2(ruta: "assets/images/ficha_1_v.png")
                  ),
                  Positioned(
                      bottom: 70,
                      left: 40,
                      child: FichaValor2(ruta: "assets/images/ficha_1_v.png")
                  ),
                  Positioned(
                      bottom: 80,
                      left: 40,
                      child: FichaValor2(ruta: "assets/images/ficha_2_v.png")
                  ),
                  Positioned(
                      bottom: 90,
                      left: 40,
                      child: FichaValor2(ruta: "assets/images/ficha_2_v.png")
                  ),
                  Positioned(
                      bottom: 100,
                      left: 40,
                      child: FichaValor2(ruta: "assets/images/ficha_2_v.png")
                  ),
                ],
              )
          
          
            ],
          )),
        )
    );
  }
}

class DetectorDrag extends StatelessWidget {
  const DetectorDrag({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Home2Controller>(builder: (_)=>Positioned(
      top: 340,
      left: 410,
      child: GestureDetector(
        // onVerticalDragStart: (details){
        //   _.posInicial= details.localPosition.direction.toStringAsFixed(2);
        //
        // },


        // onVerticalDragUpdate: (details){
        //   print(details.localPosition.direction.toStringAsFixed(2));
        //   double valor = double.parse(_.posInicial);
        //   double valor2 = double.parse(details.localPosition.direction.toStringAsFixed(2));
        //   if(valor-0.1 > valor2){
        //     _.mostrar = true;
        //     _.update(["home2"]);
        //
        //   }
        // },

        onTap: (){
          _.mostrar = !_.mostrar;
          _.update(["home2"]);
        },


        // onVerticalDragEnd: (details){
        //   _.mostrar = false;
        //   _.update(["home2"]);
        //
        // },
        child: Container(
          width: 320,
          height: 400,
          decoration: BoxDecoration(
            color: Colors.transparent,
          ),
        ),
      ),
    ));
  }
}

class CartasPrincipales extends StatelessWidget {
  const CartasPrincipales({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<Home2Controller>(builder: (_)=>Positioned(
      top: 270,
      left: 410,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: 320,
          height: 400,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.8),
            borderRadius: BorderRadius.circular(15),
            boxShadow: kboxShadow,
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                child: SizedBox(
                  width: 270,
                  height: 400,
                  child: Image.asset("assets/images/carta_verde.png",fit: BoxFit.fill,),
                ),
              ),
              Positioned(
                top: 0,
                left: 50,
                child: SizedBox(
                  width: 270,
                  height: 400,
                  child: Image.asset("assets/images/carta_verde.png",fit: BoxFit.fill,),
                ),
              ),

              AnimatedPositioned(
                  top:_.mostrar?285:395,
                  left: 40,
                  duration: Duration(milliseconds: 100),
                  child: Transform(
                    transform: Matrix4.identity()
                      ..rotateZ(0.5),
                    child: SizedBox(
                      width: 270,
                      height: 400,
                      child: PlayingCardView(
                        card: PlayingCard(Suit.hearts, CardValue.jack),
                      ),
                    ),
                  )
              ),
              AnimatedPositioned(
                  curve: Curves.easeInOut,
                  top:_.mostrar?290:410,
                  left: 85,
                  duration: Duration(milliseconds: 100),
                  child: Transform(
                    transform: Matrix4.identity()
                      ..rotateZ(0.5),
                    child: SizedBox(
                      width: 270,
                      height: 400,
                      child: PlayingCardView(
                        card: PlayingCard(Suit.hearts, CardValue.jack),
                      ),
                    ),
                  )
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

class FondoFichas extends StatelessWidget {
  const FondoFichas({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(.7),
      ),
    );
  }
}

class FichaValor extends StatelessWidget {

  String valor;
  String ruta;
  String color;

  FichaValor({
    super.key,
    required this.valor,
    required this.ruta,
    required this.color,

  });

  @override
  Widget build(BuildContext context) {

    double leftValor =40;
    if(valor.length == 2){
      leftValor = 30;
    }
    if(valor.length == 3){
      leftValor = 20;
    }

    return SizedBox(
        width: 100,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                boxShadow: kboxShadow,
                borderRadius: BorderRadius.circular(50),
              ),
                child: Image.asset(ruta)
            ),
            Positioned(
              top: 25,
                left: leftValor,
                child: Text(valor,
                  style: TextStyle(fontSize: 35, color:(color=="b")? Colors.white:Colors.black, fontWeight: FontWeight.bold),
                )
            ),
          ],
        )
    );
  }
}
class FichaValor2 extends StatelessWidget {


  String ruta;


  FichaValor2({
    super.key,

    required this.ruta,


  });

  @override
  Widget build(BuildContext context) {


    return SizedBox(
        width: 100,
        child: Stack(
          children: [
            Container(
                decoration: BoxDecoration(
                  boxShadow: kboxShadow,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Image.asset(ruta)
            ),
          ],
        )
    );
  }
}