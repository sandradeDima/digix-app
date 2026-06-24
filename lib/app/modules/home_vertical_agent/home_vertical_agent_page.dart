import 'dart:ui';

import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/SidePots.dart';
import 'package:com.dima.digixpoker/app/modules/home_vertical_agent/home_vertical_agent_controller.dart';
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

// Helper function to construct proper image URLs
String buildImageUrl(String path) {
  if (path.isEmpty) return '';
  // If the path already contains a full URL, return it as-is
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return path;
  }
  // If the path starts with '/', concatenate with uri
  if (path.startsWith('/')) {
    return uri + path;
  }
  // Otherwise, add a '/' separator
  return '$uri/$path';
}

class HomeVerticalAgentPage extends StatelessWidget {
  const HomeVerticalAgentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalAgentController>(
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
                              "Esperando Inicio del Juego ",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold),
                            )),
                      ),
                    ),
                  if (_.pusherController.ronda_finalizada.isTrue)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(.7),
                      child: Center(
                        child: Container(
                            padding: EdgeInsets.all(10),
                            color: Colors.transparent,
                            child: Text(
                              "Esperando decision de ganador",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold),
                            )),
                      ),
                    ),
                  if (_.pusherController.espera_siguiente_partida.isTrue)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(.72),
                      child: Center(
                        child: Container(
                          width: 520,
                          margin: const EdgeInsets.symmetric(horizontal: 18),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B1B1B),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xffF6B630),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset('assets/images/logo_blanco.png',
                                  width: 140),
                              const SizedBox(height: 14),
                              const Text(
                                "Listo para la siguiente ronda?",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "${_.pusherController.ready_jugadores_listos.value}/${_.pusherController.ready_jugadores_totales.value} jugadores listos",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xffF6B630),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Inicio automatico en ${_.pusherController.ready_segundos_restantes.value}s",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xff4dd61d),
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        Colors.white.withOpacity(0.15),
                                    disabledForegroundColor: Colors.white70,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                  onPressed: _.pusherController
                                          .ready_local_confirmado.value
                                      ? null
                                      : _.confirmarListoSiguientePartida,
                                  child: Text(
                                    _.pusherController.ready_local_confirmado
                                            .value
                                        ? "Listo confirmado"
                                        : "Confirmar listo",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_.pusherController.esperando_dealer.isTrue)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(.7),
                      child: Center(
                        child: Text(
                          "Todos los jugadores han hecho check. Esperando al dealer para mostrar la siguiente ronda de cartas...",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  if (_.pusherController.jugador_retirado.isTrue)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(.7),
                      child: Center(
                        child: Text(
                          "Jugador retirado, esperando a que se reinicie el juego",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  if (_.pusherController.nueva_ronda_iniciando.isTrue)
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withOpacity(.8),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "RONDA NUEVA INICIANDO EN:",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 30),
                            Obx(() => Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white, width: 4),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0xff4dd61d),
                                        Color(0xff2c8a0f),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _.pusherController.countdown_ronda.value
                                          .toString(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 48,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                )),
                          ],
                        ),
                      ),
                    )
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
    return GetBuilder<HomeVerticalAgentController>(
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
    return GetBuilder<HomeVerticalAgentController>(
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
                Positioned(
                    top: 510,
                    left: 190,
                    child: Column(
                      children: [
                        // Timer Bar
                        if (_.tiempoTurno != null)
                          Obx(() {
                            double progress =
                                (_.tiempoRestante.value / (_.tiempoTurno ?? 1))
                                    .clamp(0.0, 1.0);
                            return Container(
                              width: 200,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor:
                                    progress, // Bar width reflects progress
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: (_.tiempoRestante.value >
                                            _.tiempoTurno! * (1 / 3))
                                        ? (_.tiempoRestante.value >
                                                _.tiempoTurno! * (2 / 3)
                                            ? Color(0xff71fdae)
                                            : Colors.yellow)
                                        : Colors.red,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            );
                          }),
                        const SizedBox(height: 10), // Spacing
                        // Real-Time Timer Text
                        if (_.tiempoTurno != null)
                          Obx(() {
                            String displayTime = (_.tiempoRestante.value > 0)
                                ? _.tiempoRestante.value.toStringAsFixed(1) +
                                    "s"
                                : "Se acabo el tiempo";
                            return Text(
                              displayTime,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }),
                        // add a 10 px space
                        SizedBox(
                          height: 10,
                        ),
                        Container(
                          width: 170,
                          height: 50,
                          padding: const EdgeInsets.symmetric(
                              vertical: 1, horizontal: 30),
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
                                "Bet: \$${_.CalcularApuestaTotal(_.pusherController.jugadorLocal?.value.detalle!.first.apuesta)}",
                                style: const TextStyle(
                                    color: Color(0xff71fdae),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    height: .5),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          "Apuesta Minima: ",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Image.asset("assets/images/ficha_7.png",
                                        width: 24, height: 24),
                                    SizedBox(width: 8),
                                    Text(
                                      "Raise: ",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      (2 * _.apuestaMayor).toString(),
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(
                              width: 15,
                            ),
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Image.asset(
                                        "assets/images/ficha_amarilla.png",
                                        width: 24,
                                        height: 24),
                                    SizedBox(width: 8),
                                    Text(
                                      "Call: ",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      _.apuestaMayor.toString(),
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    )),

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
                  top: 295,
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
                // Positioned(
                //   top: 150,
                //   left: MediaQuery.of(context).size.width / 2 - 65,
                //   child: Column(
                //     children: [
                //       Text(
                //         "POT",
                //         style: TextStyle(
                //             color: Colors.white,
                //             fontSize: 22,
                //             fontWeight: FontWeight.bold),
                //       ),
                //       Text(
                //         "\$" + _.montoBote,
                //         style: TextStyle(
                //             color: Color(0xff71fdae),
                //             fontSize: 22,
                //             fontWeight: FontWeight.bold),
                //       ),
                //     ],
                //   ),
                // ),
                GetBuilder<HomeVerticalAgentController>(
                  id: "pots",
                  builder: (_) {
                    if (_.sidePots.isEmpty) return const SizedBox.shrink();

                    return Positioned(
                      top: 150,
                      left: (MediaQuery.of(context).size.width / 2) - 135,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "POTS:",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: 180,
                            height: 100, // Height for 2 rows of pots
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 12,
                                runSpacing: 16,
                                children: _.sidePots
                                    .map((p) => _SidePotCard(pot: p))
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                // tu apuesta
                // Positioned(
                //   top: 450,
                //   left: 215,
                //   child: Container(
                //     width: 170,
                //     height: 50,
                //     padding:
                //         const EdgeInsets.symmetric(vertical: 1, horizontal: 30),
                //     decoration: BoxDecoration(
                //       color: Colors.black.withOpacity(0.3),
                //       borderRadius: BorderRadius.circular(10),
                //     ),
                //     child: Column(
                //       children: [
                //         const Text(
                //           "TÚ",
                //           style: TextStyle(
                //             color: Colors.white,
                //             fontSize: 18,
                //             fontWeight: FontWeight.bold,
                //           ),
                //         ),
                //         Text(
                //           "Bet: \$${_.CalcularApuestaTotal(_.pusherController.jugadorLocal?.value.detalle!.first.apuesta)}",
                //           style: const TextStyle(
                //               color: Color(0xff71fdae),
                //               fontSize: 18,
                //               fontWeight: FontWeight.bold,
                //               height: .5),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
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
                  child: GestureDetector(
                    onTap: () => {_.tapTimeBank()},
                    child: Container(
                        decoration: BoxDecoration(
                          // color: _.timeBanksRestantes != null &&
                          //         _.timeBanksRestantes! > 0
                          //     ? const Color(0xff4dd61d)
                          //     : Colors.grey,
                          color: Colors.grey,
                          gradient: _.timeBanksRestantes != null &&
                                  _.timeBanksRestantes! > 0
                              ? LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xff4dd61d),
                                    Color(0xff2c8a0f),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.grey,
                                    Colors.black12,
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
                              child: Text(
                                  _.timeBanksRestantes != null
                                      ? _.timeBanksRestantes.toString()
                                      : "0",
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
                ),

                //fichasIconos
                if (1 > 0) ...[
                  //iconos fichas izquierda
                  Positioned(
                    top: 160,
                    left: 225,
                    child: Column(
                      children: [
                        Transform(
                            transform: Matrix4.identity()..rotateZ(4.2),
                            child: Image.asset(
                              "assets/images/icono-fichas.png",
                              width: 30,
                            )),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 235,
                    left: 180,
                    child: Row(
                      children: [
                        Transform(
                            transform: Matrix4.identity()..rotateZ(3.6),
                            child: Image.asset(
                              "assets/images/icono-fichas.png",
                              width: 30,
                            )),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 320,
                    left: 180,
                    child: Row(
                      children: [
                        Transform(
                            transform: Matrix4.identity()..rotateZ(3.18),
                            child: Image.asset(
                              "assets/images/icono-fichas.png",
                              width: 30,
                            )),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 470,
                    left: 180,
                    child: Row(
                      children: [
                        Transform(
                            transform: Matrix4.identity()..rotateZ(3.18),
                            child: Image.asset(
                              "assets/images/icono-fichas.png",
                              width: 30,
                            )),
                      ],
                    ),
                  ),
                  //iconos fichas derecha
                  Positioned(
                    top: 133,
                    right: 240,
                    child: Row(
                      children: [
                        Transform(
                            transform: Matrix4.identity()..rotateZ(-1.1),
                            child: Image.asset(
                              "assets/images/icono-fichas.png",
                              width: 30,
                            )),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 175,
                    right: 180,
                    child: Row(
                      children: [
                        Transform(
                            transform: Matrix4.identity()..rotateZ(-0.4),
                            child: Image.asset(
                              "assets/images/icono-fichas.png",
                              width: 30,
                            )),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 265,
                    right: 150,
                    child: Row(
                      children: [
                        Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 415,
                    right: 150,
                    child: Row(
                      children: [
                        Image.asset(
                          "assets/images/icono-fichas.png",
                          width: 30,
                        ),
                      ],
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
                  if (_.pusherController.jugador1?.value != null)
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
                  if (_.pusherController.jugador2?.value != null)
                    //carta2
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
                  if (_.pusherController.jugador3?.value != null)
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

                  //carta4
                  if (_.pusherController.jugador4?.value != null)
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
                  if (_.pusherController.jugador8?.value != null)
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
                  if (_.pusherController.jugador7?.value != null)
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
                  if (_.pusherController.jugador6?.value != null)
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
                  if (_.pusherController.jugador5?.value != null)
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
                      ? PlayerSeat(
                          isRightAligned: false,
                          jugador: _.pusherController.jugador1!.value,
                          topX1: 390,
                          topX2: 412,
                          topX3: 470,
                          leftX1: -10,
                          leftX2: 3,
                          leftX3: 180,
                          rotacion: 3.18,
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
                      ? PlayerSeat(
                          isRightAligned: false,
                          jugador: _.pusherController.jugador2!.value,
                          topX1: 240,
                          topX2: 264,
                          topX3: 320,
                          leftX1: -10,
                          leftX2: 3,
                          leftX3: 180,
                          rotacion: 3.18,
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
                      ? PlayerSeat(
                          isRightAligned: false,
                          jugador: _.pusherController.jugador3!.value,
                          topX1: 90,
                          topX2: 132,
                          topX3: 235,
                          leftX1: 10,
                          leftX2: 20,
                          leftX3: 180,
                          rotacion: 3.6,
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
                      ? PlayerSeat(
                          isRightAligned: false,
                          jugador: _.pusherController.jugador4!.value,
                          topX1: -20,
                          topX2: 20,
                          topX3: 160,
                          leftX1: 130,
                          leftX2: 110,
                          leftX3: 225,
                          rotacion: 4.2,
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
                  // jugador5
                  (_.pusherController.jugador8?.value != null)
                      ? PlayerSeat(
                          isRightAligned: true,
                          jugador: _.pusherController.jugador8!.value,
                          topX1: 390,
                          topX2: 412,
                          topX3: 415,
                          rightX1: -45,
                          rightX2: -30,
                          rightX3: 150,
                          rotacion: 0.0,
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
                      ? PlayerSeat(
                          isRightAligned: true,
                          jugador: _.pusherController.jugador7!.value,
                          topX1: 240,
                          topX2: 264,
                          topX3: 265,
                          rightX1: -45,
                          rightX2: -30,
                          rightX3: 150,
                          rotacion: 0.0,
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
                      ? PlayerSeat(
                          isRightAligned: true,
                          jugador: _.pusherController.jugador6!.value,
                          topX1: 88,
                          topX2: 132,
                          topX3: 175,
                          rightX1: -30,
                          rightX2: -12,
                          rightX3: 180,
                          rotacion: -0.4,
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
                      ? PlayerSeat(
                          isRightAligned: true,
                          jugador: _.pusherController.jugador5!.value,
                          topX1: -20,
                          topX2: 20,
                          topX3: 133,
                          rightX1: 60,
                          rightX2: 80,
                          rightX3: 240,
                          rotacion: -1.1,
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

                // Positioned(
                //     top: 550,
                //     right: 10,
                //     child: GestureDetector(
                //       onTap: _.cambiarVista,
                //       child: Container(
                //         padding: EdgeInsets.all(10),
                //         color: Colors.amber,
                //         child: Text("Cambiar Vista"),
                //       ),
                //     )),
                // Positioned(
                //     top: 590,
                //     right: 10,
                //     child: GestureDetector(
                //       onTap: _.cambiarCheckFold,
                //       child: Container(
                //         padding: EdgeInsets.all(10),
                //         color: Colors.amber,
                //         child: Text("check/fold"),
                //       ),
                //     )),
                // Positioned(
                //     top: 590,
                //     right: 100,
                //     child: GestureDetector(
                //       onTap: _.cambiarAllInCall,
                //       child: Container(
                //         padding: EdgeInsets.all(10),
                //         color: Colors.amber,
                //         child: Text("allIn/Call"),
                //       ),
                //     )),
              ],
            )));
  }
}

class PlayerSeat extends StatelessWidget {
  final double topX1;
  final double topX2;
  final double topX3; //
  final double? leftX1;
  final double? leftX2;
  final double? leftX3; //
  final double? rightX1;
  final double? rightX2;
  final double? rightX3; //posicion de las fichas y apuestas
  final double rotacion;
  final Jugador jugador;
  final bool isRightAligned;

  PlayerSeat({
    required this.topX1,
    required this.topX2,
    required this.topX3,
    this.leftX1,
    this.leftX2,
    this.leftX3,
    this.rightX1,
    this.rightX2,
    this.rightX3,
    required this.rotacion,
    required this.jugador,
    this.isRightAligned = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeVerticalAgentController>(
        builder: (_) => Positioned(
              top: _.mostrarCartas ? topX1 : topX2,
              left: isRightAligned ? null : (_.mostrarCartas ? leftX1 : leftX2),
              right:
                  isRightAligned ? (_.mostrarCartas ? rightX1 : rightX2) : null,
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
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
                        jugador.detalle!.first.es_turno == "1"
                            ? Container(
                                height: 30,
                                width: 200,
                                decoration: BoxDecoration(
                                  color: Color.fromARGB(255, 134, 134, 134),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                      strokeWidth: 2.0,
                                    ),
                                  ),
                                ),
                              )
                            :
                            //container with a chip icon to the left and the users bet to the right
                            Container(
                                height: 30,
                                width: 200,
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                    color: Color.fromARGB(255, 134, 134, 134),
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10))),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Image.asset("assets/images/ficha_2.png",
                                        width: 15),
                                    Text(
                                        jugador.detalle!.first.apuesta
                                            .toString(),
                                        style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white)),
                                  ],
                                ),
                              ),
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
                              image: NetworkImage(
                                  buildImageUrl(jugador.profilePhotoPath)),
                              fit: BoxFit.cover),
                          border: Border.all(color: _.colorBorde, width: 2)),
                    ),
                  ),
                  if (jugador.detalle!.first.isBigBlind > 0)
                    RolMano(
                      texto: "BB",
                      lefX1: isRightAligned ? null : leftX1,
                      rightx1: isRightAligned ? rightX1 : null,
                    ),
                  if (jugador.detalle!.first.isSmallBlind > 0)
                    RolMano(
                      texto: "SB",
                      lefX1: isRightAligned ? null : leftX1,
                      rightx1: isRightAligned ? rightX1 : null,
                    ),
                  if (jugador.detalle!.first.isDealer > 0)
                    RolMano(
                      texto: "D",
                      lefX1: isRightAligned ? null : leftX1,
                      rightx1: isRightAligned ? rightX1 : null,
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
        child: Row(
          children: [
            Center(
                child: Text(
              texto,
              style: TextStyle(
                  color: Colors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            )),
          ],
        ),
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
    return GetBuilder<HomeVerticalAgentController>(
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
                                  GestureDetector(
                                    onTap: () {
                                      if (!_.canFold()) {
                                        _.mostrarAccionNoPermitida();
                                        return;
                                      }
                                      _.fold();
                                    },
                                    child: Container(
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
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      (int.parse(_.CalcularApuestaTotal(_.pusherController.jugadorLocal?.value.detalle!.first.apuesta)) ==
                                                  _.apuestaMayor &&
                                              _.pusherController.jugadorLocal !=
                                                  null &&
                                              _.pusherController.jugadorLocal!.value
                                                      .detalle !=
                                                  null &&
                                              _
                                                      .pusherController
                                                      .jugadorLocal!
                                                      .value
                                                      .detalle!
                                                      .first
                                                      .es_turno ==
                                                  "1" &&
                                              _.totalFichas >= _.apuestaMayor &&
                                              int.parse(_
                                                      .pusherController
                                                      .jugadorLocal!
                                                      .value
                                                      .saldo) >=
                                                  _.apuestaMayor)
                                          ? _.mostrarMensaje(
                                              "Apuesta realizada correctamente", _.check,
                                              puedeEjecutar: _.canCheck)
                                          : null;
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xff4dd61d),
                                        gradient: (int.parse(
                                                        _.CalcularApuestaTotal(_
                                                            .pusherController
                                                            .jugadorLocal
                                                            ?.value
                                                            .detalle!
                                                            .first
                                                            .apuesta)) ==
                                                    _.apuestaMayor &&
                                                _.pusherController.jugadorLocal !=
                                                    null &&
                                                _.pusherController.jugadorLocal!
                                                        .value.detalle !=
                                                    null &&
                                                _
                                                        .pusherController
                                                        .jugadorLocal!
                                                        .value
                                                        .detalle!
                                                        .first
                                                        .es_turno ==
                                                    "1" &&
                                                _.totalFichas >=
                                                    _.apuestaMayor &&
                                                int.parse(_.pusherController.jugadorLocal!.value.saldo) >=
                                                    _.apuestaMayor)
                                            ? LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Color(0xff4dd61d),
                                                  Color(0xff2c8a0f),
                                                ],
                                              )
                                            : LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Colors.grey,
                                                  const Color.fromARGB(
                                                      255, 68, 68, 68),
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
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      (_.apuestaMayor > (int.parse(_.CalcularApuestaTotal(_.pusherController.jugadorLocal?.value.detalle!.first.apuesta))) &&
                                              _.pusherController.jugadorLocal !=
                                                  null &&
                                              _.pusherController.jugadorLocal!
                                                      .value.detalle !=
                                                  null &&
                                              _
                                                      .pusherController
                                                      .jugadorLocal!
                                                      .value
                                                      .detalle!
                                                      .first
                                                      .es_turno ==
                                                  "1" &&
                                              _.totalFichas >= _.apuestaMayor &&
                                              int.parse(_
                                                      .pusherController
                                                      .jugadorLocal!
                                                      .value
                                                      .saldo) >=
                                                  _.apuestaMayor)
                                          ? _.mostrarMensaje(
                                              "Apuesta realizada correctamente",
                                              _.call,
                                              puedeEjecutar: _.canCall)
                                          : null;
                                    },
                                    child: Container(
                                        decoration: BoxDecoration(
                                          gradient: (_.apuestaMayor >
                                                      (int.parse(
                                                          _.CalcularApuestaTotal(_
                                                              .pusherController
                                                              .jugadorLocal
                                                              ?.value
                                                              .detalle!
                                                              .first
                                                              .apuesta))) &&
                                                  _.pusherController
                                                          .jugadorLocal !=
                                                      null &&
                                                  _.pusherController.jugadorLocal!
                                                          .value.detalle !=
                                                      null &&
                                                  _
                                                          .pusherController
                                                          .jugadorLocal!
                                                          .value
                                                          .detalle!
                                                          .first
                                                          .es_turno ==
                                                      "1" &&
                                                  _.totalFichas >=
                                                      _.apuestaMayor &&
                                                  int.parse(_.pusherController.jugadorLocal!.value.saldo) >=
                                                      _.apuestaMayor)
                                              ? LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Color(0xff4dd61d),
                                                    Color(0xff2c8a0f),
                                                  ],
                                                )
                                              : LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                  colors: [
                                                    Colors.grey,
                                                    const Color.fromARGB(
                                                        255, 68, 68, 68),
                                                  ],
                                                ),
                                          borderRadius:
                                              BorderRadius.circular(40),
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
                                            Text(
                                                "\$ ${_.apuestaMayor.toString()}",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.1),
                                                textAlign: TextAlign.center),
                                          ],
                                        )),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      _.mostrarMensaje(
                                          "Apuesta realizada correctamente",
                                          _.allIn,
                                          puedeEjecutar: _.canAllIn);
                                    },
                                    child: Container(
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
                                          borderRadius:
                                              BorderRadius.circular(40),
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
                                            Text("\$ ${_.totalFichas}",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                    height: 1.1),
                                                textAlign: TextAlign.center),
                                          ],
                                        )),
                                  ),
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
                                                  image: NetworkImage(
                                                      buildImageUrl(_
                                                          .pusherController
                                                          .jugadorLocal!
                                                          .value
                                                          .profilePhotoPath)))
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
                                          SizedBox(
                                            width: 120,
                                            child: Text(
                                              _.pusherController.jugadorLocal
                                                      ?.value.username ??
                                                  "Cargando",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              softWrap: false,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18),
                                            ),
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

                            Positioned(
                                top: 130,
                                left: 250,
                                child: (_.pusherController.datosOk.isTrue)
                                    ? _CartaJugador(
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
                                            .valor)
                                    : Image.asset(
                                        "assets/images/carta-textura.png",
                                        width: 130)),

                            Positioned(
                              top: 130,
                              left: 290,
                              child: (_.pusherController.datosOk.isTrue)
                                  ? _CartaJugador(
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
                                          .valor)
                                  : Image.asset(
                                      "assets/images/carta-textura.png",
                                      width: 130),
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

class _SidePotCard extends StatelessWidget {
  const _SidePotCard({required this.pot, super.key});
  final SidePot pot;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // chips + amount
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(.55),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/icono-fichas.png', width: 20),
                const SizedBox(width: 4),
                Text('\$${pot.amount}',
                    style: const TextStyle(
                        color: Color(0xff71fdae),
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // two avatars
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              pot.avatarUrls.length,
              (i) => Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                child: CircleAvatar(
                  radius: 11,
                  backgroundImage:
                      NetworkImage(buildImageUrl(pot.avatarUrls[i])),
                ),
              ),
            ),
          )
        ],
      );
}

class _CartaJugador extends StatelessWidget {
  final String palo;
  final String valor;

  _CartaJugador({
    required this.palo,
    required this.valor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    Suit suit = Suit.clubs;
    CardValue cardValue = CardValue.two;

    final normalizedSuit = palo
        .trim()
        .toLowerCase()
        .replaceAll("á", "a")
        .replaceAll("é", "e")
        .replaceAll("í", "i")
        .replaceAll("ó", "o")
        .replaceAll("ú", "u");
    switch (normalizedSuit) {
      case "corazon":
      case "corazones":
      case "heart":
      case "hearts":
        suit = Suit.hearts;
        break;
      case "diamante":
      case "diamantes":
      case "diamond":
      case "diamonds":
        suit = Suit.diamonds;
        break;
      case "trebol":
      case "treboles":
      case "club":
      case "clubs":
        suit = Suit.clubs;
        break;
      case "pica":
      case "picas":
      case "spade":
      case "spades":
        suit = Suit.spades;
        break;
    }
    final normalizedValue = valor.trim().toUpperCase();
    switch (normalizedValue) {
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
    return GetBuilder<HomeVerticalAgentController>(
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
