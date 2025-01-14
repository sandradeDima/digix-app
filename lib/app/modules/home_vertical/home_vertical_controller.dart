import 'dart:ffi';

import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestInfoMesa.dart';
import 'package:com.dima.digixpoker/app/data/repositories/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_flip_card/controllers/flip_card_controllers.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../data/models/Ficha.dart';
import '../../global_controller/pusher_controller.dart';

class HomeVerticalController extends GetxController {
  final _storage = Get.find<FlutterSecureStorage>();
  final pusherController = Get.find<PusherController>();
  final repository = Get.find<HomeRepository>();
  Jugador? jugador;
  String montoBote = "0";
  var en_espera = true.obs;
  List<FlipCardController> flipCardControllers =
      List<FlipCardController>.generate(
    5,
    (_) => FlipCardController(),
  );
  var flippedCards = List<bool>.filled(5, false).obs;

  void flipCard(int index) async {
    if (!flippedCards[index] && flipCardControllers[index] != null) {
      flipCardControllers[index].flipcard(); // Trigger the flip animation
      flippedCards[index] = true; // Update the internal state
      update(["mesaGeneral"]); // Ensure UI updates
      await Future.delayed(Duration(milliseconds: 1500));
    }
  }

  Ficha ficha1 = Ficha(
      top: 715,
      left: 25,
      cantFichas: 0,
      valor: 5,
      image: "assets/images/ficha_one.png",
      imageTop: "assets/images/ficha1_inclinada.png");
  Ficha ficha2 = Ficha(
      top: 715,
      left: 115,
      cantFichas: 0,
      valor: 10,
      image: "assets/images/ficha_two.png",
      imageTop: "assets/images/ficha2_inclinada.png");
  Ficha ficha3 = Ficha(
      top: 715,
      left: 205,
      cantFichas: 0,
      valor: 25,
      image: "assets/images/ficha_three.png",
      imageTop: "assets/images/ficha3_inclinada.png");
  Ficha ficha4 = Ficha(
      top: 715,
      left: 295,
      cantFichas: 0,
      valor: 50,
      image: "assets/images/ficha_four.png",
      imageTop: "assets/images/ficha4_inclinada.png");
  Ficha ficha5 = Ficha(
      top: 715,
      left: 385,
      cantFichas: 0,
      valor: 100,
      image: "assets/images/ficha_five.png",
      imageTop: "assets/images/ficha5_inclinada.png");
  Ficha ficha6 = Ficha(
      top: 715,
      left: 475,
      cantFichas: 0,
      valor: 500,
      image: "assets/images/ficha_six.png",
      imageTop: "assets/images/ficha6_inclinada.png");
  Ficha ficha7 = Ficha(
      top: 715,
      left: 565,
      cantFichas: 0,
      valor: 1000,
      image: "assets/images/ficha_seven.png",
      imageTop: "assets/images/ficha7_inclinada.png");

  List<Ficha> listaApuestas = [];

  double topApuesta = 440;
  double leftApuesta = 220;
  double alturaApuesta = 30;

  int totalFichas = 0;
  int totalApuesta = 0;

  bool mostrarVacio = true;
  bool mostrarAvatar = false;
  bool mostrarCartas = false;
  bool mostrarCartasMesa = false;

  Color colorSuperior = Colors.deepPurple.shade50;
  Color colorInferior = Colors.black.withOpacity(1);
  Color colorBorde = Colors.white;

  String checkFold = "CHECK";
  Color colorCheck = const Color(0xff4dd61d);
  Color colorFold = const Color(0xffd42d16);

  String allInCall = "";
  Color colorAll = const Color(0xffF6B630);
  Color colorCall = const Color(0xff4dd61d);

  int vista = 2;

  @override
  void onInit() async {
    String code = await getCodigoMesa();
    await pusherController.conectarCanal("channel-$code");
    update(["mesaVerde"]);
    await getInfoMesa();
    distribuirSaldoaFichas();
    determinarTotales();

    super.onInit();
  }

  Future<String> getCodigoMesa() async {
    return await _storage.read(key: "codigoMesa") ?? "no-mesa";
  }

  getInfoMesa() async {
    RequestInfoMesa? response = await repository.getInfoMesa();
    // pusherController.en_espera.value = response?.partida.estadoPartida=="en_espera";
    totalFichas = (pusherController.jugadorLocal != null)
        ? int.parse(pusherController.jugadorLocal!.value.saldo)
        : 0;
    update(["mesaGeneral"]);
  }

  Future<String> getCodigoUser() async {
    return await _storage.read(key: "jugador") ?? "no-jugador";
  }

  logout() async {
    await _storage.delete(key: "token");
    await _storage.delete(key: "jugador");
    //pusherController.pusher.disconnect();
    Get.offAllNamed("/login");
  }

  distribuirSaldoaFichas() {
    if (totalFichas > 1000) {
      int aux = totalFichas ~/ 1000;
      ficha7.cantFichas = aux;
      totalFichas = totalFichas - (aux * 1000);
    }

    print(totalFichas);
    if (totalFichas > 500) {
      int aux = totalFichas ~/ 500;
      ficha6.cantFichas = aux;
      totalFichas = totalFichas - (aux * 500);
    }

    if (totalFichas > 100) {
      int aux = totalFichas ~/ 100;
      ficha5.cantFichas = aux;
      totalFichas = totalFichas - (aux * 100);
    }

    if (totalFichas > 50) {
      int aux = totalFichas ~/ 50;
      ficha4.cantFichas = aux;
      totalFichas = totalFichas - (aux * 50);
    }

    if (totalFichas > 25) {
      int aux = totalFichas ~/ 25;
      ficha3.cantFichas = aux;
      totalFichas = totalFichas - (aux * 25);
    }

    if (totalFichas > 10) {
      int aux = totalFichas ~/ 10;
      ficha2.cantFichas = aux;
      totalFichas = totalFichas - (aux * 10);
    }

    if (totalFichas > 5) {
      int aux = totalFichas ~/ 5;
      ficha1.cantFichas = aux;
      totalFichas = totalFichas - (aux * 5);
    }
  }

  ///funciones propias del juego
  cambiarVista() {
    if (vista == 1) {
      mostrarVacio = true;
      mostrarCartas = false;
      mostrarAvatar = false;

      vista = 2;
      update(["mesaGeneral"]);
      return;
    }

    if (vista == 2) {
      mostrarVacio = false;
      mostrarCartas = false;
      mostrarAvatar = true;

      vista = 3;
      update(["mesaGeneral"]);
      return;
    }

    if (vista == 3) {
      mostrarVacio = false;
      mostrarCartas = true;
      mostrarAvatar = true;

      vista = 1;
      update(["mesaGeneral"]);
      return;
    }
  }

  mostrarCartasMesaF() {
    mostrarCartasMesa = !mostrarCartasMesa;
    update(["mesaGeneral"]);
  }

  cambiarCheckFold() {
    String aux =
        (checkFold == "CHECK") ? checkFold = "FOLD" : checkFold = "CHECK";
    allInCall = "";
    update(["mesaGeneral"]);
    return aux;
  }

  cambiarAllInCall() {
    String aux =
        (allInCall == "All IN") ? allInCall = "CALL" : allInCall = "All IN";
    checkFold = "";
    update(["mesaGeneral"]);
    print(allInCall);
    return aux;
  }

  determinarTotales() {
    int totalFicha1 = ficha1.valor * ficha1.cantFichas;
    int totalFicha2 = ficha2.valor * ficha2.cantFichas;
    int totalFicha3 = ficha3.valor * ficha3.cantFichas;
    int totalFicha4 = ficha4.valor * ficha4.cantFichas;
    int totalFicha5 = ficha5.valor * ficha5.cantFichas;
    int totalFicha6 = ficha6.valor * ficha6.cantFichas;
    int totalFicha7 = ficha7.valor * ficha7.cantFichas;

    totalFichas = totalFicha1 +
        totalFicha2 +
        totalFicha3 +
        totalFicha4 +
        totalFicha5 +
        totalFicha6 +
        totalFicha7;
    for (var element in listaApuestas) {
      totalApuesta = totalApuesta + element.valor;
    }
    update(["mesaVerde", "mesaGeneral"]);
  }

  moverApuesta(DragUpdateDetails details) {
    double posicion = (200 - (listaApuestas.length.toDouble()));

    topApuesta = details.globalPosition.dy - posicion;
    update(["apuesta"]);
    if ((details.globalPosition.dy - posicion) > 500) {
      topApuesta = 500;
      update(["apuesta"]);
    }
  }

  apuestaMovida(DragEndDetails details) {
    if (topApuesta > 360) {
      topApuesta = 440;
      update(["apuesta"]);
    } else {
      mostrarMensaje("Apuesta Ejecutada");
    }
  }

  asignarFichaLista(Ficha ficha) {
    listaApuestas.add(ficha);
  }

  quitarFichaLista(Ficha ficha) {
    if (listaApuestas.isNotEmpty) {
      for (var element in listaApuestas) {
        if (element.valor == ficha.valor) {
          listaApuestas.remove(element);
          update(["apuesta"]);

          return;
        }
      }
    }
  }

  existeFichaValor(Ficha ficha) {
    return listaApuestas.indexWhere((element) => ficha.valor == element.valor);
  }

  verificarMontoDescontar(Ficha ficha) {
    if (ficha.valor <= totalApuesta) {
      int aux = totalApuesta - ficha.valor;
      List<Ficha> nuevaLista = [];

      while (aux >= 1000) {
        nuevaLista.add(ficha7);
        aux = aux - 1000;
      }

      while (aux >= 500) {
        nuevaLista.add(ficha6);
        aux = aux - 500;
      }

      while (aux >= 100) {
        nuevaLista.add(ficha5);
        aux = aux - 100;
      }

      while (aux >= 50) {
        nuevaLista.add(ficha4);
        aux = aux - 50;
      }

      while (aux >= 25) {
        nuevaLista.add(ficha3);
        aux = aux - 25;
      }

      while (aux >= 10) {
        nuevaLista.add(ficha2);
        aux = aux - 10;
      }

      while (aux >= 5) {
        nuevaLista.add(ficha1);
        aux = aux - 5;
      }

      listaApuestas = nuevaLista;
      ficha.cantFichas++;
      determinarTotales();
      update(["apuesta"]);
    }
  }

  colocarFichaMonton(Ficha ficha) {
    if ((ficha.top) < 750) {
      ficha.top = 715;
      if (ficha.cantFichas > 0) {
        ficha.cantFichas--;
        asignarFichaLista(ficha);
        determinarTotales();
        update(["apuesta"]);
      }
    }
  }

  quitarFichaMonton(Ficha ficha) {
    if (ficha.top > 800) {
      ficha.top = 715;

      if (listaApuestas.isNotEmpty) {
        if (existeFichaValor(ficha) != -1) {
          ficha.cantFichas++;
          quitarFichaLista(ficha);
          determinarTotales();
        } else {
          verificarMontoDescontar(ficha);
        }
      }
    }
  }

  movimientoFinalizado(DraggableDetails details, Ficha ficha) {
    colocarFichaMonton(ficha);
    quitarFichaMonton(ficha);
    ficha.top = 715;
    update(["fichas"]);
  }

  moverFicha(DragUpdateDetails details, Ficha ficha) {
    ficha.top = details.globalPosition.dy;
  }

  convertirFicha(
    DragTargetDetails details,
    Ficha fichaConvertible,
  ) {
    Ficha fichaConvertir = details.data;
    if (fichaConvertir.valor > fichaConvertible.valor) {
      convertirCuandoFichaMayor(fichaConvertir, fichaConvertible);
    } else {
      convertirCuandoFichaMenor(fichaConvertible, fichaConvertir);
    }
  }

  convertirCuandoFichaMayor(Ficha fichaConvertir, Ficha fichaConvertible) {
    if (fichaConvertir.cantFichas > 0) {
      double cantidad = fichaConvertir.valor / fichaConvertible.valor;

      if (cantidad != 2.5) {
        fichaConvertible.cantFichas =
            fichaConvertible.cantFichas + cantidad.toInt();
        fichaConvertir.cantFichas = fichaConvertir.cantFichas - 1;
        update(["fichas"]);
        return;
      }
    }
  }

  convertirCuandoFichaMenor(Ficha fichaMayor, Ficha fichaMenor) {
    if (fichaMenor.cantFichas > 0) {
      double cantidad = fichaMayor.valor / fichaMenor.valor;

      if (cantidad != 2.5 && cantidad < fichaMenor.cantFichas) {
        fichaMenor.cantFichas = fichaMenor.cantFichas - cantidad.toInt();
        fichaMayor.cantFichas = fichaMayor.cantFichas + 1;
        update(["fichas"]);
        return;
      }
    }
  }

  void mostrarMensaje(String mensaje) {
    Get.dialog(
      AlertDialog(
        actions: [
          ElevatedButton(
            onPressed: () {
              Get.back();
              topApuesta = 440;
              update(["apuesta"]);
            },
            child: const Text("Aceptar"),
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: Center(
          child: Column(
            children: [
              Image.asset('assets/images/logo_blanco.png', width: 300),
              const SizedBox(
                height: 20,
              ),
              Text(
                mensaje,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
    );
  }

  String getSuit(String palo) {
    switch (palo) {
      case "corazones":
        return "♥";
      case "diamantes":
        return "♦";
      case "picas":
        return "♠";
      case "treboles":
        return "♣";
      default:
        return "";
    }
  }
}
