import 'dart:ui';

import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/modules/home_vertical/home_vertical_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_flip_card/flipcard/flip_card.dart';
import 'package:flutter_flip_card/flutter_flip_card.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:playing_cards/playing_cards.dart';
import 'package:collection/collection.dart';

import '../../data/models/Ficha.dart';
import '../../utils/constants.dart';

class HomeVerticalPage extends StatelessWidget {
  const HomeVerticalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        id: "juego",
        builder: (_) => Scaffold(
                body: Obx(
              () => Stack(
                children: [
                  FondoNegro(),
                  //logout momentaneo
                  Positioned(
                    top: 40,
                    left: 20,
                    child: GestureDetector(
                        onTap: _.logout,
                        child: const Icon(
                          FontAwesomeIcons.bars,
                          color: Colors.white,
                          size: 30,
                        )),
                  ),
                  Mesa(),
                  CuadroVerde(),
                  Fichas(),
                  Apuesta(),

                  ///cover
                  if (_.pusherController.en_espera.isTrue)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(.7),
                      child: Center(
                        child: Container(
                            padding: EdgeInsets.all(5),
                            color: Colors.white,
                            child: Text(
                              "Esperando Inicio del Juego",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold),
                            )),
                      ),
                    ),
                ],
              ),
            )));
  }
}

class Apuesta extends StatelessWidget {
  const Apuesta({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        id: "apuesta",
        builder: (_) => AnimatedPositioned(
              duration: Duration(milliseconds: 100),
              top: _.topApuesta,
              left: _.leftApuesta,
              child: GestureDetector(
                onVerticalDragUpdate: _.moverApuesta,
                onVerticalDragEnd: _.apuestaMovida,
                child: Container(
                  alignment: AlignmentDirectional.bottomCenter,
                  width: 230,
                  height: 120,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ////columnas traseras

                      if (_.listaApuestas.length > 100)
                        Positioned(
                          top: -10,
                          left: 45,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        100,
                                        (_.listaApuestas.length > 120
                                            ? 120
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 120)
                        Positioned(
                          top: -10,
                          left: 80,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        120,
                                        (_.listaApuestas.length > 140
                                            ? 140
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 140)
                        Positioned(
                          top: -10,
                          left: 115,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        140,
                                        (_.listaApuestas.length > 160
                                            ? 160
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 160)
                        Positioned(
                          top: -10,
                          left: 150,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        160,
                                        (_.listaApuestas.length > 180
                                            ? 180
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      /////columnas delanteras

                      if (_.listaApuestas.isNotEmpty)
                        Positioned(
                          top: 0,
                          left: 100,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        0,
                                        (_.listaApuestas.length > 20
                                            ? 20
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 20)
                        Positioned(
                          top: 0,
                          left: 65,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        20,
                                        (_.listaApuestas.length > 40
                                            ? 40
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 40)
                        Positioned(
                          top: 0,
                          left: 135,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        40,
                                        (_.listaApuestas.length > 60
                                            ? 60
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 60)
                        Positioned(
                          top: 0,
                          left: 30,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        60,
                                        (_.listaApuestas.length > 80
                                            ? 80
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),

                      if (_.listaApuestas.length > 80)
                        Positioned(
                          top: 0,
                          left: 170,
                          height: 120,
                          child: SizedBox(
                            width: 40,
                            height: 120,
                            child: Stack(
                              children: [
                                ..._.listaApuestas
                                    .getRange(
                                        80,
                                        (_.listaApuestas.length > 100
                                            ? 100
                                            : _.listaApuestas.length))
                                    .mapIndexed((index, element) => (index < 20)
                                        ? Positioned(
                                            bottom: index * 2.5,
                                            child: Image.asset(
                                              element.imageTop,
                                              width: 30,
                                            ),
                                          )
                                        : Container())
                                    .toList(),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ));
  }
}

class Mesa extends StatelessWidget {
  const Mesa({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        id: "mesaGeneral",
        builder: (_) => Positioned(
            left: 40,
            top: 40,
            width: 600,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                //mesa
                Image.asset("assets/images/mesa-verde.png"),
                //logo
                Positioned(
                  top: 500,
                  left: 222,
                  child: Image.asset(
                    "assets/images/logo-digix.png",
                    width: 150,
                  ),
                ),

                //cartasMesa
                // if (_.mostrarCartasMesa &&
                //     _.pusherController.cartas_comunitarias.length > 0)
                //   Positioned(
                //       top: 225,
                //       left: 199,
                //       child: Container(
                //         width: 200,
                //         child: Row(
                //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //           children: [
                //             Container(
                //               height: 60,
                //               width: 45,
                //               padding: EdgeInsets.all(3),
                //               decoration: BoxDecoration(
                //                 color: Colors.white,
                //                 borderRadius: BorderRadius.circular(5),
                //                 boxShadow: kboxShadow,
                //               ),
                //               child: Column(
                //                 crossAxisAlignment: CrossAxisAlignment.start,
                //                 children: [
                //                   Container(
                //                     child: Column(
                //                       children: [
                //                         Text(
                //                           _.pusherController
                //                               .cartas_comunitarias[0].valor,
                //                           style: TextStyle(
                //                               fontSize: 20,
                //                               fontWeight: FontWeight.bold,
                //                               height: .8,
                //                               color: Colors.red),
                //                         ),
                //                         Text(
                //                           "♦",
                //                           style: TextStyle(
                //                               fontSize: 8,
                //                               fontWeight: FontWeight.bold,
                //                               height: .8,
                //                               color: Colors.red),
                //                         )
                //                       ],
                //                     ),
                //                   ),
                //                   Container(
                //                       margin: EdgeInsets.only(top: 7),
                //                       alignment: Alignment.topRight,
                //                       child: Text(
                //                         "♦",
                //                         style: TextStyle(
                //                             fontSize: 22,
                //                             fontWeight: FontWeight.bold,
                //                             height: .8,
                //                             color: Colors.red),
                //                       )),
                //                 ],
                //               ),
                //             ),
                //             Container(
                //               height: 60,
                //               width: 45,
                //               padding: EdgeInsets.all(3),
                //               decoration: BoxDecoration(
                //                 color: Colors.white,
                //                 borderRadius: BorderRadius.circular(5),
                //                 boxShadow: kboxShadow,
                //               ),
                //               child: Column(
                //                 crossAxisAlignment: CrossAxisAlignment.start,
                //                 children: [
                //                   Container(
                //                     child: Column(
                //                       children: [
                //                         Text(
                //                           _.pusherController
                //                               .cartas_comunitarias[1].valor,
                //                           style: TextStyle(
                //                               fontSize: 20,
                //                               fontWeight: FontWeight.bold,
                //                               height: .8,
                //                               color: Colors.black),
                //                         ),
                //                         Text(
                //                           "♠",
                //                           style: TextStyle(
                //                               fontSize: 8,
                //                               fontWeight: FontWeight.bold,
                //                               height: .8,
                //                               color: Colors.black),
                //                         )
                //                       ],
                //                     ),
                //                   ),
                //                   Container(
                //                       margin: EdgeInsets.only(top: 7),
                //                       alignment: Alignment.bottomRight,
                //                       child: Text(
                //                         "♠",
                //                         style: TextStyle(
                //                             fontSize: 22,
                //                             fontWeight: FontWeight.bold,
                //                             height: .8,
                //                             color: Colors.black),
                //                       )),
                //                 ],
                //               ),
                //             ),
                //             Container(
                //               height: 60,
                //               width: 45,
                //               padding: EdgeInsets.all(3),
                //               decoration: BoxDecoration(
                //                 color: Colors.white,
                //                 borderRadius: BorderRadius.circular(5),
                //                 boxShadow: kboxShadow,
                //               ),
                //               child: Column(
                //                 crossAxisAlignment: CrossAxisAlignment.start,
                //                 children: [
                //                   Container(
                //                     child: Column(
                //                       children: [
                //                         Text(
                //                           _.pusherController
                //                               .cartas_comunitarias[2].valor,
                //                           style: TextStyle(
                //                               fontSize: 20,
                //                               fontWeight: FontWeight.bold,
                //                               height: .8,
                //                               color: Colors.red),
                //                         ),
                //                         Text(
                //                           "♥",
                //                           style: TextStyle(
                //                             fontSize: 8,
                //                             fontWeight: FontWeight.bold,
                //                             height: .8,
                //                           ),
                //                         ),
                //                       ],
                //                     ),
                //                   ),
                //                   Container(
                //                       margin: EdgeInsets.only(top: 7),
                //                       alignment: Alignment.bottomRight,
                //                       child: Text(
                //                         "♥",
                //                         style: TextStyle(
                //                             fontSize: 22,
                //                             fontWeight: FontWeight.bold,
                //                             height: .8,
                //                             color: Colors.black),
                //                       )),
                //                 ],
                //               ),
                //             ),
                // Container(
                //   height: 60,
                //   width: 45,
                //   padding: EdgeInsets.all(3),
                //   decoration: BoxDecoration(
                //     color: Colors.white,
                //     borderRadius: BorderRadius.circular(5),
                //     boxShadow: kboxShadow,
                //   ),
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Container(
                //         child: Column(
                //           children: [
                //             Text(
                //               "A",
                //               style: TextStyle(
                //                   fontSize: 20,
                //                   fontWeight: FontWeight.bold,
                //                   height: .8,
                //                   color: Colors.black),
                //             ),
                //             Text(
                //               "♣",
                //               style: TextStyle(
                //                 fontSize: 8,
                //                 fontWeight: FontWeight.bold,
                //                 height: .8,
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //       Container(
                //           margin: EdgeInsets.only(top: 7),
                //           alignment: Alignment.bottomRight,
                //           child: Text(
                //             "♣",
                //             style: TextStyle(
                //                 fontSize: 22,
                //                 fontWeight: FontWeight.bold,
                //                 height: .8,
                //                 color: Colors.black),
                //           )),
                //     ],
                //   ),
                // ),
                //           ],
                //         ),
                //       )),
                Positioned(
                  top: 200,
                  left: 199,
                  child: Container(
                    width: 200,
                    height:
                        200, // Define a fixed height that matches the card layout
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: List.generate(5, (index) {
                        return FlipCard(
                          controller: _
                              .flipCardControllers[index], // Use the controller
                          rotateSide:
                              RotateSide.right, // Rotate the card to the right
                          onTapFlipping: false, // Disable touch-based flipping
                          frontWidget: Container(
                            height: 60,
                            width: 45,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                    "assets/images/carta-textura.png"),
                                fit: BoxFit.fitHeight,
                              ),
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: kboxShadow,
                            ),
                          ),
                          backWidget: Container(
                            height: 40,
                            width: 40,
                            margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
                            padding: EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: kboxShadow,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  child: Column(
                                    children: [
                                      Text(
                                        _.pusherController.cartas_comunitarias
                                                    .length >
                                                index
                                            ? _
                                                .pusherController
                                                .cartas_comunitarias[index]
                                                .valor
                                            : "",
                                        style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            height: .8,
                                            color: Colors.black),
                                      ),
                                      Text(
                                        _.pusherController.cartas_comunitarias
                                                    .length >
                                                index
                                            ? _.getSuit(_
                                                .pusherController
                                                .cartas_comunitarias[index]
                                                .palo)
                                            : "",
                                        style: TextStyle(
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                          height: .8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                    margin: EdgeInsets.only(top: 7),
                                    alignment: Alignment.bottomRight,
                                    child: Text(
                                      _.pusherController.cartas_comunitarias
                                                  .length >
                                              index
                                          ? _.getSuit(_.pusherController
                                              .cartas_comunitarias[index].palo)
                                          : "",
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          height: .8,
                                          color: Colors.black),
                                    )),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),

                //pot
                Positioned(
                  top: 150,
                  left: MediaQuery.of(context).size.width / 2 - 65,
                  child: Column(
                    children: [
                      Text(
                        "POT",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "\$" + _.montoBote,
                        style: TextStyle(
                            color: Color(0xff71fdae),
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // tu apuesta
                Positioned(
                  top: 380,
                  left: 215,
                  child: Container(
                    width: 170,
                    height: 50,
                    padding:
                        const EdgeInsets.symmetric(vertical: 1, horizontal: 30),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "TÚ",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Bet: \$${_.pusherController.jugadorLocal?.value.detalle!.first.apuesta}",
                          style: const TextStyle(
                              color: Color(0xff71fdae),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              height: .5),
                        ),
                      ],
                    ),
                  ),
                ),
                // straddle
                Positioned(
                  top: 500,
                  left: 90,
                  child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xff4dd61d),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xffd42d16),
                            Color(0xff6e170b),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      width: 100,
                      child: const Column(
                        children: [
                          Text("STRADDLE",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1),
                              textAlign: TextAlign.center),
                          Text("\$ 50",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1),
                              textAlign: TextAlign.center),
                        ],
                      )),
                ),
                //time bank
                Positioned(
                  top: 500,
                  right: 90,
                  child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xff4dd61d),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xff4dd61d),
                            Color(0xff2c8a0f),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 10),
                      width: 100,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              const Text("TIME",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      height: 1.1),
                                  textAlign: TextAlign.center),
                              const Text("BANK",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      height: 1.1),
                                  textAlign: TextAlign.center),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                                vertical: 3, horizontal: 7),
                            decoration: BoxDecoration(
                                color: Color(0xff08572b),
                                borderRadius: BorderRadius.circular(100)),
                            child: const Text("3",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    height: 1.1),
                                textAlign: TextAlign.center),
                          )
                        ],
                      )),
                ),

                //fichasIconos
                if (1 > 0) ...[
                  //iconos fichas izquierda
                  Positioned(
                    top: 110,
                    left: 200,
                    child: Column(
                      children: [
                        Image.asset(
                          "assets/images/ficha_amarilla.png",
                          width: 20,
                        ),
                        Text(
                          "12000",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 235,
                    left: 180,
                    child: Transform(
                        transform: Matrix4.identity()..rotateZ(3.6),
                        child: Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        )),
                  ),
                  Positioned(
                    top: 320,
                    left: 180,
                    child: Transform(
                        transform: Matrix4.identity()..rotateZ(3.18),
                        child: Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        )),
                  ),
                  Positioned(
                    top: 470,
                    left: 180,
                    child: Transform(
                        transform: Matrix4.identity()..rotateZ(3.18),
                        child: Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        )),
                  ),
                  //iconos fichas derecha
                  Positioned(
                    top: 133,
                    right: 240,
                    child: Transform(
                        transform: Matrix4.identity()..rotateZ(-1.1),
                        child: Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        )),
                  ),
                  Positioned(
                    top: 175,
                    right: 180,
                    child: Transform(
                        transform: Matrix4.identity()..rotateZ(-0.4),
                        child: Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        )),
                  ),
                  Positioned(
                    top: 265,
                    right: 150,
                    child: Image.asset(
                      "assets/images/icono-fichas.png",
                      width: 30,
                    ),
                  ),
                  Positioned(
                    top: 415,
                    right: 150,
                    child: Image.asset(
                      "assets/images/icono-fichas.png",
                      width: 30,
                    ),
                  ),
                ],

                //allIn Call
                if (1 > 0) ...[
                  Positioned(
                      left: 130,
                      top: 423,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                      left: 130,
                      top: 274,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                    left: 153,
                    top: 171,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(0.44),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 238,
                    top: 95,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(1.1),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),

                  //bet derecha
                  Positioned(
                      right: 128,
                      top: 425,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                      right: 128,
                      top: 274,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                    right: 158,
                    top: 170,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(-0.4),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 230,
                    top: 109,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(-1.1),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.allInCall == "CALL")
                              ? _.colorCall
                              : _.colorAll,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.allInCall,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),
                ],

                //check fold
                if (0 > 1) ...[
                  Positioned(
                      left: 93,
                      top: 420,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                      left: 93,
                      top: 270,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                    left: 120,
                    top: 155,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(0.4),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 215,
                    top: 68,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(1),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),

                  //bet derecha
                  Positioned(
                      right: 90,
                      top: 420,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                      right: 90,
                      top: 270,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      )),
                  Positioned(
                    right: 118,
                    top: 155,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(-0.4),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 200,
                    top: 85,
                    child: Transform(
                      transform: Matrix4.identity()..rotateZ(-1),
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(vertical: 5, horizontal: 2),
                        decoration: BoxDecoration(
                          color: (_.checkFold == "CHECK")
                              ? _.colorCheck
                              : _.colorFold,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: RotatedBox(
                            quarterTurns: 1,
                            child: Text(
                              _.checkFold,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 10),
                            )),
                      ),
                    ),
                  ),
                ],

                if (_.mostrarCartas)
                  //cartas izquierda
                  ...[
                  //carta4
                  Positioned(
                      left: -15,
                      top: 400,
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              "assets/images/carta-textura.png",
                              width: 60,
                            ),
                            Positioned(
                                left: 30,
                                child: Image.asset(
                                  "assets/images/carta-textura.png",
                                  width: 60,
                                ))
                          ],
                        ),
                      )),

                  //carta3
                  Positioned(
                      left: -15,
                      top: 250,
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              "assets/images/carta-textura.png",
                              width: 60,
                            ),
                            Positioned(
                                left: 30,
                                child: Image.asset(
                                  "assets/images/carta-textura.png",
                                  width: 60,
                                ))
                          ],
                        ),
                      )),

                  //carta2
                  Positioned(
                      left: 20,
                      top: 90,
                      child: Transform(
                        transform: Matrix4.identity()..rotateZ(0.4),
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Image.asset(
                                "assets/images/carta-textura.png",
                                width: 60,
                              ),
                              Positioned(
                                  left: 30,
                                  child: Image.asset(
                                    "assets/images/carta-textura.png",
                                    width: 60,
                                  ))
                            ],
                          ),
                        ),
                      )),

                  //carta1
                  Positioned(
                      left: 180,
                      top: -25,
                      child: Transform(
                        transform: Matrix4.identity()..rotateZ(1.1),
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Image.asset(
                                "assets/images/carta-textura.png",
                                width: 60,
                              ),
                              Positioned(
                                  left: 30,
                                  child: Image.asset(
                                    "assets/images/carta-textura.png",
                                    width: 60,
                                  ))
                            ],
                          ),
                        ),
                      )),

                  //cartas derecha

                  //carta5
                  Positioned(
                      right: -20,
                      top: 400,
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              "assets/images/carta-textura.png",
                              width: 60,
                            ),
                            Positioned(
                                left: 30,
                                child: Image.asset(
                                  "assets/images/carta-textura.png",
                                  width: 60,
                                ))
                          ],
                        ),
                      )),
                  //carta6
                  Positioned(
                      right: -20,
                      top: 250,
                      child: RotatedBox(
                        quarterTurns: 1,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image.asset(
                              "assets/images/carta-textura.png",
                              width: 60,
                            ),
                            Positioned(
                                left: 30,
                                child: Image.asset(
                                  "assets/images/carta-textura.png",
                                  width: 60,
                                ))
                          ],
                        ),
                      )),
                  //carta7
                  Positioned(
                      right: 10,
                      top: 120,
                      child: Transform(
                        transform: Matrix4.identity()..rotateZ(-0.4),
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Image.asset(
                                "assets/images/carta-textura.png",
                                width: 60,
                              ),
                              Positioned(
                                  left: 30,
                                  child: Image.asset(
                                    "assets/images/carta-textura.png",
                                    width: 60,
                                  ))
                            ],
                          ),
                        ),
                      )),
                  //carta8
                  Positioned(
                      right: 120,
                      top: 60,
                      child: Transform(
                        transform: Matrix4.identity()..rotateZ(-1.1),
                        child: RotatedBox(
                          quarterTurns: 1,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Image.asset(
                                "assets/images/carta-textura.png",
                                width: 60,
                              ),
                              Positioned(
                                  left: 30,
                                  child: Image.asset(
                                    "assets/images/carta-textura.png",
                                    width: 60,
                                  ))
                            ],
                          ),
                        ),
                      )),
                ],

                //avatares
                ...[
                  //jugador1
                  (_.pusherController.jugador1?.value != null)
                      ? _Silla(
                          jugador: _.pusherController.jugador1!.value,
                          topX1: 390,
                          topX2: 412,
                          lefX1: -10,
                          lefX2: 3,
                        )
                      : Positioned(
                          top: 425,
                          left: 55,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                  //jugador2
                  (_.pusherController.jugador2?.value != null)
                      ? _Silla(
                          jugador: _.pusherController.jugador2!.value,
                          topX1: 240,
                          topX2: 264,
                          lefX1: -10,
                          lefX2: 3,
                        )
                      : Positioned(
                          top: 275,
                          left: 55,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                  //jugador3
                  (_.pusherController.jugador3?.value != null)
                      ? _Silla(
                          jugador: _.pusherController.jugador3!.value,
                          topX1: 90,
                          topX2: 132,
                          lefX1: 10,
                          lefX2: 20,
                        )
                      : Positioned(
                          top: 145,
                          left: 75,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                  //jugador4
                  (_.pusherController.jugador4?.value != null)
                      ? _Silla(
                          jugador: _.pusherController.jugador4!.value,
                          topX1: -20,
                          topX2: 20,
                          lefX1: 130,
                          lefX2: 110,
                        )
                      : Positioned(
                          top: 43,
                          left: 165,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                  //jugador5
                  (_.pusherController.jugador8?.value != null)
                      ? SillaDerecha(
                          jugador: _.pusherController.jugador8!.value,
                          topX1: 390,
                          topX2: 412,
                          rightX1: -45,
                          rightX2: -30,
                        )
                      : Positioned(
                          top: 425,
                          right: 50,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                  //jugador6
                  (_.pusherController.jugador7?.value != null)
                      ? SillaDerecha(
                          jugador: _.pusherController.jugador7!.value,
                          topX1: 240,
                          topX2: 264,
                          rightX1: -45,
                          rightX2: -30,
                        )
                      : Positioned(
                          top: 275,
                          right: 50,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                  //jugador7
                  (_.pusherController.jugador6?.value != null)
                      ? SillaDerecha(
                          jugador: _.pusherController.jugador6!.value,
                          topX1: 88,
                          topX2: 132,
                          rightX1: -30,
                          rightX2: -12,
                        )
                      : Positioned(
                          top: 145,
                          right: 71,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),

                  //jugador8
                  (_.pusherController.jugador5?.value != null)
                      ? SillaDerecha(
                          jugador: _.pusherController.jugador5!.value,
                          topX1: -20,
                          topX2: 20,
                          rightX1: 60,
                          rightX2: 80,
                        )
                      : Positioned(
                          top: 45,
                          right: 160,
                          child: Container(
                            width: 25,
                            height: 25,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white54,
                                border: Border.all(
                                  color: Color(0xff71fdae),
                                )),
                            child: Icon(
                              FontAwesomeIcons.plus,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                ],

                Positioned(
                    top: 550,
                    right: 10,
                    child: GestureDetector(
                      onTap: _.cambiarVista,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        color: Colors.amber,
                        child: Text("Cambiar Vista"),
                      ),
                    )),
                Positioned(
                    top: 590,
                    right: 10,
                    child: GestureDetector(
                      onTap: _.cambiarCheckFold,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        color: Colors.amber,
                        child: Text("check/fold"),
                      ),
                    )),
                Positioned(
                    top: 590,
                    right: 100,
                    child: GestureDetector(
                      onTap: _.cambiarAllInCall,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        color: Colors.amber,
                        child: Text("allIn/Call"),
                      ),
                    )),
              ],
            )));
  }
}

class SillaDerecha extends StatelessWidget {
  double topX1;
  double topX2;
  double rightX1;
  double rightX2;
  Jugador jugador;

  SillaDerecha({
    required this.topX1,
    required this.topX2,
    required this.rightX1,
    required this.rightX2,
    required this.jugador,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        builder: (_) => Positioned(
              top: _.mostrarCartas ? topX1 : topX2,
              right: _.mostrarCartas ? rightX1 : rightX2,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 70,
                    child: Column(
                      children: [
                        Container(
                          height: 25,
                          decoration: BoxDecoration(
                              color: _.colorSuperior,
                              borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(10))),
                          child: Center(
                            child: Text(
                              "    ${jugador.username}",
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Container(
                          height: 25,
                          decoration: BoxDecoration(
                              color: _.colorInferior,
                              borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(10))),
                          child: Center(
                            child: Text("    ${jugador.saldo}",
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ),
                        Text(
                          jugador.detalle!.first.posicionJugadorEnSilla
                              .toString(),
                          style: TextStyle(color: Colors.white),
                        )
                      ],
                    ),
                  ),
                  Positioned(
                    left: -30,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          image: DecorationImage(
                              image:
                                  NetworkImage(uri + jugador.profilePhotoPath),
                              fit: BoxFit.cover),
                          border: Border.all(color: _.colorBorde, width: 2)),
                    ),
                  ),
                  if (jugador.detalle!.first.isBigBlind > 0)
                    RolMano(
                      texto: "BB",
                      rightx1: rightX1,
                    ),
                  if (jugador.detalle!.first.isSmallBlind > 0)
                    RolMano(
                      texto: "SB",
                      rightx1: rightX1,
                    ),
                  if (jugador.detalle!.first.isDealer > 0)
                    RolMano(
                      texto: "D",
                      rightx1: rightX1,
                    ),
                ],
              ),
            ));
  }
}

class _Silla extends StatelessWidget {
  double topX1;
  double topX2;
  double lefX1;
  double lefX2;
  Jugador jugador;
  _Silla({
    required this.topX1,
    required this.topX2,
    required this.lefX1,
    required this.lefX2,
    required this.jugador,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        builder: (_) => Positioned(
              top: _.mostrarCartas ? topX1 : topX2,
              left: _.mostrarCartas ? lefX1 : lefX2,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 70,
                    child: Column(
                      children: [
                        Container(
                          height: 25,
                          decoration: BoxDecoration(
                              color: _.colorSuperior,
                              borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(10))),
                          child: Center(
                            child: Text(
                              "    ${jugador.username}",
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Container(
                          height: 25,
                          decoration: BoxDecoration(
                              color: _.colorInferior,
                              borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(10))),
                          child: Center(
                            child: Text("    ${jugador.saldo}",
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ),
                        Text(
                          jugador.detalle!.first.posicionJugadorEnSilla
                              .toString(),
                          style: TextStyle(color: Colors.white),
                        )
                      ],
                    ),
                  ),
                  Positioned(
                    left: -30,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          image: DecorationImage(
                              image:
                                  NetworkImage(uri + jugador.profilePhotoPath),
                              fit: BoxFit.cover),
                          border: Border.all(color: _.colorBorde, width: 2)),
                    ),
                  ),
                  if (jugador.detalle!.first.isBigBlind > 0)
                    RolMano(
                      texto: "BB",
                      lefX1: lefX1,
                    ),
                  if (jugador.detalle!.first.isSmallBlind > 0)
                    RolMano(
                      texto: "SB",
                      lefX1: lefX1,
                    ),
                  if (jugador.detalle!.first.isDealer > 0)
                    RolMano(
                      texto: "D",
                      lefX1: lefX1,
                    ),
                ],
              ),
            ));
  }
}

class RolMano extends StatelessWidget {
  String texto;
  double? lefX1;
  double? rightx1;
  RolMano({
    required this.texto,
    this.lefX1,
    this.rightx1,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    double posicionLeft = 0;
    double posicionTopLeft = 0;
    double posicionTopRight = 0;
    double posicioRight = 0;
    if (lefX1 != null && lefX1! < 0) {
      posicionLeft = 90;
      posicionTopLeft = 15;
    }
    if (lefX1 != null && lefX1! > 0 && lefX1! < 100) {
      posicionLeft = 101;
      posicionTopLeft = 15;
    }
    if (lefX1 != null && lefX1! > 0 && lefX1! > 100) {
      posicionLeft = 50;
      posicionTopLeft = 78;
    }

    if (rightx1 != null && rightx1! < 0) {
      posicioRight = 124;
      posicionTopRight = 24;
    }
    if (rightx1 != null && rightx1! < -30) {
      posicioRight = 120;
      posicionTopRight = 24;
    }

    if (rightx1 != null && rightx1! > 0) {
      posicioRight = 70;
      posicionTopRight = 83;
    }

    return Positioned(
      left: (lefX1 != null) ? posicionLeft : null,
      right: (rightx1 != null) ? posicioRight : null,
      top: (lefX1 != null) ? posicionTopLeft : posicionTopRight,
      child: Container(
        padding: EdgeInsets.all(1),
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Center(
            child: Text(
          texto,
          style: TextStyle(
              color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold),
        )),
      ),
    );
  }
}

class FondoNegro extends StatelessWidget {
  const FondoNegro({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      decoration: const BoxDecoration(
        image: DecorationImage(
            image: AssetImage("assets/images/Fondocortado.png"),
            fit: BoxFit.cover),
      ),
    );
  }
}

class CuadroVerde extends StatelessWidget {
  const CuadroVerde({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        id: "mesaVerde",
        builder: (_) => Positioned(
              bottom: 0,
              child: Obx(() => Stack(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height * 0.30,
                        color: const Color(0xff08572B),
                        child: Stack(
                          children: [
                            // sombra
                            Container(
                              height: 60,
                              color: Colors.black.withOpacity(0.3),
                            ),
                            //logo digix
                            Positioned(
                                left: (MediaQuery.of(context).size.width / 2) -
                                    135,
                                top: 140,
                                width: 250,
                                child: Image.asset(
                                    "assets/images/logo-digix.png")),
                            //botones
                            Positioned(
                              right: 40,
                              top: 80,
                              child: Column(
                                children: [
                                  Container(
                                    child: const Text(
                                      "FOLD",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffd42d16),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xffd42d16),
                                          Color(0xff6e170b),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    width: 150,
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xff4dd61d),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xff4dd61d),
                                          Color(0xff2c8a0f),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10),
                                    width: 150,
                                    child: const Text("CHECK",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                        textAlign: TextAlign.center),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xff4dd61d),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xff4dd61d),
                                            Color(0xff2c8a0f),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      width: 150,
                                      child: Column(
                                        children: [
                                          const Text("CALL",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.1),
                                              textAlign: TextAlign.center),
                                          const Text("\$ 1400",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.1),
                                              textAlign: TextAlign.center),
                                        ],
                                      )),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xff4dd61d),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xffF6B630),
                                            Color(0xffBE8817),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      width: 150,
                                      child: Column(
                                        children: [
                                          const Text("ALL IN",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.1),
                                              textAlign: TextAlign.center),
                                          const Text("\$ 10 000",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  height: 1.1),
                                              textAlign: TextAlign.center),
                                        ],
                                      )),
                                ],
                              ),
                            ),
                            // jugador
                            Positioned(
                                left: 35,
                                top: 110,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Image.asset(
                                      "assets/images/textura1.png",
                                      width: 130,
                                    ),
                                    Positioned(
                                      top: -40,
                                      left: 10,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color(0xffd42d16),
                                              Color(0xff6e170b),
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(100),
                                        ),
                                        width: 110,
                                        height: 110,
                                      ),
                                    ),
                                    Positioned(
                                      top: -35.7,
                                      left: 15,
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(100),
                                          image: (_.pusherController
                                                      .jugadorLocal !=
                                                  null)
                                              ? DecorationImage(
                                                  image: NetworkImage(uri +
                                                      _
                                                          .pusherController
                                                          .jugadorLocal!
                                                          .value
                                                          .profilePhotoPath))
                                              : const DecorationImage(
                                                  image: AssetImage(
                                                      "assets/images/mercury.jpg"),
                                                  fit: BoxFit.cover),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 80,
                                      left: 5,
                                      child: Column(
                                        children: [
                                          Text(
                                            _.pusherController.jugadorLocal
                                                    ?.value.username ??
                                                "Cargando",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 18),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: const Color(0xffd42d16),
                                              gradient: const LinearGradient(
                                                begin: Alignment.bottomRight,
                                                end: Alignment.bottomLeft,
                                                colors: [
                                                  Color(0xffd42d16),
                                                  Color(0xff6e170b),
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 1,
                                            ),
                                            width: 120,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Image.asset(
                                                    "assets/images/creditos.png",
                                                    width: 20),
                                                Text(
                                                  _.totalFichas.toString() ??
                                                      "0",
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          // Container(
                                          //   child: Row(
                                          //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          //     children: [
                                          //       Image.asset("assets/images/diamantes.png", width: 20),
                                          //       const Text("2 000", style: TextStyle(color: Colors.white, fontSize: 18),textAlign: TextAlign.center,),
                                          //     ],
                                          //   ),
                                          //   decoration: BoxDecoration(
                                          //     color: const Color(0xffd42d16),
                                          //     gradient:  const LinearGradient(
                                          //       begin: Alignment.bottomRight,
                                          //       end: Alignment.bottomLeft,
                                          //       colors:[
                                          //         Color(0xff1654b1),
                                          //         Color(0xff143463),
                                          //       ],
                                          //     ),
                                          //     borderRadius: BorderRadius.circular(10),
                                          //   ),
                                          //   padding: const EdgeInsets.symmetric(vertical: 1,),
                                          //   width: 120,
                                          // ),
                                        ],
                                      ),
                                    )
                                  ],
                                )),

                            //Cartas

                            // Positioned(
                            //     top: 130,
                            //     left: 250,
                            //     child: (_.pusherController.datosOk.isTrue)
                            //         ? _CartaJugador(
                            //             palo: _
                            //                 .pusherController
                            //                 .jugadorLocal!
                            //                 .value
                            //                 .detalle!
                            //                 .first
                            //                 .cartas!
                            //                 .first
                            //                 .palo,
                            //             valor: _
                            //                 .pusherController
                            //                 .jugadorLocal!
                            //                 .value
                            //                 .detalle!
                            //                 .first
                            //                 .cartas!
                            //                 .first
                            //                 .valor)
                            //         : Image.asset(
                            //             "assets/images/carta-textura.png",
                            //             width: 130)),

                            // Positioned(
                            //   top: 130,
                            //   left: 290,
                            //   child: (_.pusherController.datosOk.isTrue)
                            //       ? _CartaJugador(
                            //           palo: _
                            //               .pusherController
                            //               .jugadorLocal!
                            //               .value
                            //               .detalle!
                            //               .first
                            //               .cartas!
                            //               .last
                            //               .palo,
                            //           valor: _
                            //               .pusherController
                            //               .jugadorLocal!
                            //               .value
                            //               .detalle!
                            //               .first
                            //               .cartas!
                            //               .last
                            //               .valor)
                            //       : Image.asset(
                            //           "assets/images/carta-textura.png",
                            //           width: 130),
                            // ),

                            Positioned(
                              top: 130,
                              left: 250,
                              child: (_.pusherController.datosOk.isTrue)
                                  ? PeelingCard(
                                      faceUpCard: _CartaJugador(
                                        palo: _
                                            .pusherController
                                            .jugadorLocal!
                                            .value
                                            .detalle!
                                            .first
                                            .cartas!
                                            .first
                                            .palo,
                                        valor: _
                                            .pusherController
                                            .jugadorLocal!
                                            .value
                                            .detalle!
                                            .first
                                            .cartas!
                                            .first
                                            .valor,
                                      ),
                                    )
                                  : PeelingCard(
                                      faceUpCard: Image.asset(
                                        "assets/images/carta-textura.png",
                                        width: 130,
                                      ),
                                    ),
                            ),

                            Positioned(
                              top: 130,
                              left: 290,
                              child: (_.pusherController.datosOk.isTrue)
                                  ? PeelingCard(
                                      faceUpCard: _CartaJugador(
                                        palo: _
                                            .pusherController
                                            .jugadorLocal!
                                            .value
                                            .detalle!
                                            .first
                                            .cartas!
                                            .last
                                            .palo,
                                        valor: _
                                            .pusherController
                                            .jugadorLocal!
                                            .value
                                            .detalle!
                                            .first
                                            .cartas!
                                            .last
                                            .valor,
                                      ),
                                    )
                                  : PeelingCard(
                                      faceUpCard: Image.asset(
                                        "assets/images/carta-textura.png",
                                        width: 130,
                                      ),
                                    ),
                            ),

                            Positioned(
                                top: 80,
                                left: 250,
                                child: Container(
                                  padding: EdgeInsets.only(right: 7),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.black,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(100),
                                            color: Colors.white54,
                                            border: Border.all(
                                              color: Color(0xff71fdae),
                                            )),
                                        child: Icon(
                                          FontAwesomeIcons.plus,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 10,
                                      ),
                                      Text("\$ ${_.totalFichas}",
                                          style: TextStyle(
                                              color: Color(0xff71fdae),
                                              fontSize: 25,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                )),
                          ],
                        ),
                      ),
                    ],
                  )),
            ));
  }
}

class _CartaJugador extends StatelessWidget {
  String palo;
  String valor;

  _CartaJugador({
    required this.palo,
    required this.valor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    Suit suit = Suit.clubs;
    CardValue cardValue = CardValue.two;

    switch (palo) {
      case "corazon":
        suit = Suit.hearts;
        break;
      case "diamante":
        suit = Suit.diamonds;
        break;
      case "trebol":
        suit = Suit.clubs;
        break;
      case "pica":
        suit = Suit.spades;
        break;
    }
    switch (valor) {
      case "2":
        cardValue = CardValue.two;
        break;
      case "3":
        cardValue = CardValue.three;
        break;
      case "4":
        cardValue = CardValue.four;
        break;
      case "5":
        cardValue = CardValue.five;
        break;
      case "6":
        cardValue = CardValue.six;
        break;
      case "7":
        cardValue = CardValue.seven;
        break;
      case "8":
        cardValue = CardValue.eight;
        break;
      case "9":
        cardValue = CardValue.nine;
        break;
      case "10":
        cardValue = CardValue.ten;
        break;
      case "J":
        cardValue = CardValue.jack;
        break;
      case "Q":
        cardValue = CardValue.queen;
        break;
      case "K":
        cardValue = CardValue.king;
        break;
      case "A":
        cardValue = CardValue.ace;
        break;
    }

    return Container(
        width: 130, child: PlayingCardView(card: PlayingCard(suit, cardValue)));
  }
}

class Fichas extends StatelessWidget {
  const Fichas({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalController>(
        id: "fichas",
        builder: (_) => Stack(
              fit: StackFit.expand,
              children: [
                AnimatedPositioned(
                  top: _.ficha1.top,
                  left: _.ficha1.left,
                  duration: Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha1,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha1);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha1);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(
                          _.ficha1.image,
                          width: 90,
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha1.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha1.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha1.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha1);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha1.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha1.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  top: _.ficha2.top,
                  left: _.ficha2.left,
                  duration: Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha2,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha2);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha2);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(_.ficha2.image, width: 90),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ], //
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha2.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha2.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha2.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha2);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha2.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha2.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  top: _.ficha3.top,
                  left: _.ficha3.left,
                  duration: Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha3,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha3);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha3);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(
                          _.ficha3.image,
                          width: 90,
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha3.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha3.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha3.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha3);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha3.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha3.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  top: _.ficha4.top,
                  left: _.ficha4.left,
                  duration: Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha4,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha4);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha4);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(
                          _.ficha4.image,
                          width: 90,
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha4.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha4.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha4.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha4);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha4.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha4.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  top: _.ficha5.top,
                  left: _.ficha5.left,
                  duration: Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha5,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha5);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha5);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(
                          _.ficha5.image,
                          width: 90,
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha5.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha5.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha5.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha5);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha5.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha5.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  top: _.ficha6.top,
                  left: _.ficha6.left,
                  duration: const Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha6,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha6);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha6);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(
                          _.ficha6.image,
                          width: 90,
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha6.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha6.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha6.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha6);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha6.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha6.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedPositioned(
                  top: _.ficha7.top,
                  left: _.ficha7.left,
                  duration: const Duration(milliseconds: 100),
                  child: Draggable<Ficha>(
                    data: _.ficha7,
                    onDragEnd: (details) {
                      _.movimientoFinalizado(details, _.ficha7);
                    },
                    onDragUpdate: (details) {
                      _.moverFicha(details, _.ficha7);
                    },
                    feedback: Stack(
                      children: [
                        Image.asset(_.ficha7.image, width: 90),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha7.cantFichas.toString(),
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: _.ficha7.cantFichas > 99 ? 12 : 18,
                                  decoration: TextDecoration.none),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        DragTarget<Ficha>(
                          builder: (context, data, rejected) =>
                              Image.asset(_.ficha7.image, width: 90),
                          onWillAcceptWithDetails: (data) => true,
                          onAcceptWithDetails: (data) {
                            _.convertirFicha(data, _.ficha7);
                          },
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffd42d16),
                                  Color(0xff6e170b),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.white),
                            ),
                            child: Center(
                                child: Text(
                              _.ficha7.cantFichas.toString(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _.ficha7.cantFichas > 99 ? 12 : 18,
                              ),
                              textAlign: TextAlign.center,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ));
  }
}

class CardPeelClipper extends CustomClipper<Path> {
  final double revealPercent;

  CardPeelClipper(this.revealPercent);

  @override
  Path getClip(Size size) {
    final path = Path();

    // Start at the top-left corner
    path.moveTo(0, 0);

    // Top edge
    path.lineTo(size.width * (1 - revealPercent), 0);

    // Diagonal/Bezier curve to bottom-left corner
    path.quadraticBezierTo(
      size.width * (1 - revealPercent / 2), // Control point horizontally
      size.height * revealPercent, // Control point vertically
      0, // End at bottom-left
      size.height * revealPercent,
    );

    // Left edge
    path.lineTo(0, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CardPeelClipper oldClipper) {
    return oldClipper.revealPercent != revealPercent;
  }
}

class PeelingCard extends StatefulWidget {
  final Widget faceUpCard;

  const PeelingCard({required this.faceUpCard, Key? key}) : super(key: key);

  @override
  _PeelingCardState createState() => _PeelingCardState();
}

class _PeelingCardState extends State<PeelingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _revealPercent =
      0.0; // Tracks how much the card is revealed (0.0 - 1.0)

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _onDragUpdate(DragUpdateDetails details) {
    print("drag update");
    print(widget.faceUpCard);
    setState(() {
      // Update reveal percent based on vertical drag distance
      _revealPercent += details.delta.dy / 100; // Adjust sensitivity if needed
      _revealPercent = _revealPercent.clamp(0.0, 1.0); // Keep it in bounds
    });
  }

  void _onDragEnd(DragEndDetails details) {
    // Snap back to face-down state if not sufficiently revealed
    if (_revealPercent < 0.5) {
      _controller
          .animateBack(0.0, duration: const Duration(milliseconds: 200))
          .then((_) {
        setState(() {
          _revealPercent = 0.0;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      child: Stack(
        children: [
          // Revealed portion: Face-up card
          ClipPath(
            clipper: CardPeelClipper(_revealPercent),
            child: widget.faceUpCard,
          ),
          // Face-down card remains visible
          Image.asset(
            "assets/images/carta-textura.png",
            width: 130,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
