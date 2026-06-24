import 'dart:async';
import 'dart:convert';
import 'dart:ffi';

import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/Partida.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestApuesta.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestInfoMesa.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestLogout.dart';
import 'package:com.dima.digixpoker/app/data/models/SidePots.dart';
import 'package:com.dima.digixpoker/app/data/repositories/home_repository.dart';
import 'package:com.dima.digixpoker/app/routes/app_routes.dart';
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
  double? tiempoTurno;
  var tiempoRestante = 0.0.obs;
  int? timeBanksRestantes;
  Timer? _timer;
  Partida? partida;
  String? ronda;
  var en_espera = true.obs;
  RxList<SidePot> sidePots = <SidePot>[].obs;

  List<FlipCardController> flipCardControllers =
      List<FlipCardController>.generate(
    5,
    (_) => FlipCardController(),
  );
  var flippedCards = List<bool>.filled(5, false).obs;

  void setAllCardsToFalse() {
    for (int i = 0; i < 5; i++) {
      flippedCards[i] = false;
    }
    update(["mesaGeneral"]);
  }

  // Reset all cards to their original back state (showing black texture)
  void resetAllCards() async {
    for (int i = 0; i < 5; i++) {
      // If the card is currently flipped (showing content), flip it back to show texture
      if (flippedCards[i]) {
        flipCardControllers[i].flipcard(); // Flip back to front (texture)
        flippedCards[i] = false; // Update the internal state
      }
    }
    update(["mesaGeneral"]); // Ensure UI updates
  }

  // Reset specific cards to their original back state (showing black texture)
  void resetSpecificCards(List<int> cardIndices) async {
    for (int i in cardIndices) {
      if (i >= 0 && i < 5 && flippedCards[i]) {
        flipCardControllers[i].flipcard(); // Flip back to front (texture)
        flippedCards[i] = false; // Update the internal state
      }
    }
    update(["mesaGeneral"]); // Ensure UI updates
  }

  // Flip specific cards in sequence, resetting them first if any are already flipped
  Future<void> flipCardsInSequence(List<int> cardIndices) async {
    // Check if any of the target cards are already flipped
    bool anyFlipped =
        cardIndices.any((i) => i >= 0 && i < 5 && flippedCards[i]);

    // If any are flipped, reset all the target cards first
    if (anyFlipped) {
      resetSpecificCards(cardIndices);
      await Future.delayed(
          Duration(milliseconds: 1000)); // Wait for reset animation
    }

    // Now flip each card in sequence
    for (int i in cardIndices) {
      if (i >= 0 && i < 5 && !flippedCards[i]) {
        flipCardControllers[i].flipcard(); // Trigger the flip animation
        flippedCards[i] = true; // Update the internal state
        update(["mesaGeneral"]); // Ensure UI updates
        await Future.delayed(
            Duration(milliseconds: 1500)); // Wait between each card
      }
    }
  }

  // Flip only the cards that aren't already flipped (for turn/river events)
  Future<void> flipNewCards(List<int> cardIndices) async {
    for (int i in cardIndices) {
      if (i >= 0 && i < 5 && !flippedCards[i]) {
        flipCardControllers[i].flipcard(); // Trigger the flip animation
        flippedCards[i] = true; // Update the internal state
        update(["mesaGeneral"]); // Ensure UI updates
        await Future.delayed(
            Duration(milliseconds: 1500)); // Wait between each card
      }
    }
  }

// helper for demo only
  void flipCard(int index) async {
    if (!flippedCards[index]) {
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
  bool mostrarAvatar = true;
  bool mostrarCartas = true;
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

  int apuestaMayor = 0;

  void _closeDialogIfOpen() {
    if (Get.isDialogOpen != true) {
      return;
    }

    final overlayContext = Get.overlayContext;
    if (overlayContext == null) {
      return;
    }

    try {
      final navigator = Navigator.of(overlayContext, rootNavigator: true);
      if (navigator.canPop()) {
        navigator.pop();
      }
    } catch (e) {
      debugPrint("[HomeVerticalController] _closeDialogIfOpen error: $e");
    }
  }

  void _showErrorFeedback(String message) {
    if (Get.overlayContext == null) {
      debugPrint("[HomeVerticalController] Error: $message");
      return;
    }

    Get.snackbar(
      "Error",
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  @override
  void onInit() async {
    print("se ejecuta onInit home vertical controller");
    super.onInit();
    String code = await getCodigoMesa();
    print("code: ${code}");
    await pusherController.conectarCanal("channel-$code");
    update(["mesaVerde"]);
    print("se ejecuta getInfoMesa");
    await getInfoMesa();
    distribuirSaldoaFichas();
    recalcularSaldo();
    determinarTotales();
    update(["fichas"]);
  }

  String demoAvatar(int i) => 'https://i.pravatar.cc/80?img=$i';

  void startTimer() {
    if (tiempoTurno == null || tiempoTurno == 0.0) {
      // Do not start the timer if tiempoTurno is not set
      return;
    }

    _timer?.cancel(); // Cancel any existing timer

    _timer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      if (tiempoRestante.value > 0) {
        tiempoRestante.value -= 0.1; // Decrease time
      } else {
        if (totalApuesta < apuestaMayor) {
          print("se deberia retirar por inactividad");
        } else {
          print("se deberia pasar el turno");
        }
        // if (totalApuesta < apuestaMayor) {
        //   mostrarMensaje("Se ha retirado por inactividad", fold);
        // } else {
        //   mostrarMensaje("Ha pasado su turno", check);
        // }
        timer.cancel(); // Stop the timer

        //update(["mesaGeneral"]); // Force a UI update (if needed)
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel(); // Cancel the timer
  }

  // Countdown timer for new round starting
  void startNewRoundCountdown() {
    pusherController.nueva_ronda_iniciando.value = true;
    pusherController.countdown_ronda.value = 5;

    Timer.periodic(Duration(seconds: 1), (timer) {
      if (pusherController.countdown_ronda.value > 1) {
        pusherController.countdown_ronda.value--;
      } else {
        timer.cancel();
        pusherController.nueva_ronda_iniciando.value = false;
        pusherController.countdown_ronda.value = 5; // Reset for next time
      }
    });
  }

  initializeTiempoTurno(String tiempoTurnoValue) {
    tiempoTurno = double.tryParse(tiempoTurnoValue) ?? 0.0;

    // Start the timer if tiempoTurno has a valid value
    if (tiempoTurno! > 0) {
      //startTimer();//
      tiempoRestante.value = tiempoTurno!; // Set the remaining time
    }

    update(["juego"]); // Update the UI to reflect the new tiempoTurno
  }

  tapTimeBank() async {
    if (timeBanksRestantes! > 0) {
      pauseTimer();
      //show loading alert dialog
      Get.dialog(
        AlertDialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          content: Center(
            child: Column(
              children: [
                Image.asset('assets/images/logo_blanco.png', width: 300),
                const SizedBox(
                  height: 20,
                ),
                const CircularProgressIndicator(), // Loading spinner
                const SizedBox(
                  height: 20,
                ),
                const Text(
                  "Usando Time Bank...",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.8),
      );
      //call api
      Requestapuesta request = await _ejecutarAccionUnificada(
        accion: "usar_timebank",
        monto: "0",
      );
      if (request.status == "success") {
        initializeTiempoTurno("20.0");
        await getInfoMesa();
        Get.back();
        update(["juego"]);
      } else {
        Get.back();
        Get.snackbar("Error", request.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    }
  }

  @override
  void onClose() {
    _timer?.cancel(); // Safely cancel the timer if it's not null
    super.onClose();
  }

  Future<String> getCodigoMesa() async {
    return await _storage.read(key: "codigoMesa") ?? "no-mesa";
  }

  getInfoMesa() async {
    print("se ejecuta getInfoMesa");
    RequestInfoMesa? response = await repository.getInfoMesa();
    print("response: ${response}");
    Partida? partida = response?.partida;
    if (partida?.estadoPartida == "en_espera") {
      pusherController.en_espera.value = true;
      update(["mesaVerde", "mesaGeneral"]);
    } else {
      print("partida?.estadoPartida: ${partida?.estadoPartida}");
    }
    pusherController.en_espera.value = partida?.estadoPartida == "en_espera";
    recalcularSaldo();
    update(["mesaGeneral"]);
  }

  void recalcularSaldo() {
    totalFichas = (pusherController.jugadorLocal != null)
        ? int.parse(pusherController.jugadorLocal!.value.saldo)
        : 0;
    print("totalFichas recalcular saldo: ${totalFichas}");
    update(["mesaGeneral", "mesaVerde"]);
  }

  Future<String> getCodigoUser() async {
    return await _storage.read(key: "jugador") ?? "no-jugador";
  }

  logout() async {
    Get.dialog(
      AlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás seguro de que deseas cerrar sesión?"),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              mostrarMensajeLogout();
            },
            child: const Text("Cerrar Sesión"),
          ),
        ],
      ),
    );
    //pusherController.pusher.disconnect();
  }

  mostrarMensajeLogout() async {
    //call logout api show loading dialog and when its done go to login screen
    Get.dialog(
      AlertDialog(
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
              const CircularProgressIndicator(), // Loading spinner
              const SizedBox(
                height: 20,
              ),
              const Text(
                "Cerrando sesión...",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
    );
    Requestlogout response = await repository.logout();
    print("response: ${json.encode(response)}");
    if (response.code == 200) {
      //show snack bar
      Get.back();
      Get.snackbar('¡Cierre de Sesion Exitoso!', response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
      //close dialog
      //go to login screen
      Get.offNamed(AppRoutes.LOGIN);
      //remove everything from secure storage
      await _storage.delete(key: "token");
      await _storage.delete(key: "jugador");
    }
  }

  distribuirSaldoaFichas() {
    //reset all the fichas first
    ficha1.cantFichas = 0;
    ficha2.cantFichas = 0;
    ficha3.cantFichas = 0;
    ficha4.cantFichas = 0;
    ficha5.cantFichas = 0;
    ficha6.cantFichas = 0;
    ficha7.cantFichas = 0;
    update(["fichas"]);
    int totalInicial = totalFichas; // Save the initial total
    if (totalInicial >= 1000) {
      int aux = totalInicial ~/ 1000;
      ficha7.cantFichas = aux;
      totalInicial = totalInicial - (aux * 1000);
    }
    print("totalInicial after 1000: ${totalInicial}");

    if (totalInicial >= 500) {
      int aux = totalInicial ~/ 500;
      ficha6.cantFichas = aux;
      totalInicial = totalInicial - (aux * 500);
    }
    print("totalInicial after 500: ${totalInicial}");

    if (totalInicial >= 100) {
      int aux = totalInicial ~/ 100;
      ficha5.cantFichas = aux;
      totalInicial = totalInicial - (aux * 100);
    }
    print("totalInicial after 100: ${totalInicial}");

    if (totalInicial >= 50) {
      int aux = totalInicial ~/ 50;
      ficha4.cantFichas = aux;
      totalInicial = totalInicial - (aux * 50);
    }
    print("totalInicial after 50: ${totalInicial}");

    if (totalInicial >= 25) {
      int aux = totalInicial ~/ 25;
      ficha3.cantFichas = aux;
      totalInicial = totalInicial - (aux * 25);
    }
    print("totalInicial after 25: ${totalInicial}");

    if (totalInicial >= 10) {
      int aux = totalInicial ~/ 10;
      ficha2.cantFichas = aux;
      totalInicial = totalInicial - (aux * 10);
    }
    print("totalInicial after 10: ${totalInicial}");

    if (totalInicial >= 5) {
      int aux = totalInicial ~/ 5;
      print("totalInicial inside 5: ${totalInicial}");
      print("aux: ${aux}");
      ficha1.cantFichas = aux;
      totalInicial = totalInicial - (aux * 5);
    }
    print("llega linea 201");
    print("totalInicial after 5: ${totalInicial}");

    update(["fichas", "mesaVerde"]);
  }

  ///funciones propias del juego
  // cambiarVista() {
  //   if (vista == 1) {
  //     mostrarVacio = true;
  //     mostrarCartas = false;
  //     mostrarAvatar = false;

  //     vista = 2;
  //     update(["mesaGeneral"]);
  //     return;
  //   }

  //   if (vista == 2) {
  //     mostrarVacio = false;
  //     mostrarCartas = false;
  //     mostrarAvatar = true;

  //     vista = 3;
  //     update(["mesaGeneral"]);
  //     return;
  //   }

  //   if (vista == 3) {
  //     mostrarVacio = false;
  //     mostrarCartas = true;
  //     mostrarAvatar = true;

  //     vista = 1;
  //     update(["mesaGeneral"]);
  //     return;
  //   }
  // }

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

    // Total chips available
    totalFichas = totalFicha1 +
        totalFicha2 +
        totalFicha3 +
        totalFicha4 +
        totalFicha5 +
        totalFicha6 +
        totalFicha7;

    // Reset total bet before recalculating
    totalApuesta = 0;
    for (var element in listaApuestas) {
      totalApuesta += element.valor;
    }

    update(["mesaVerde", "mesaGeneral", "apuesta"]); // Ensure UI updates
  }

  String CalcularApuestaTotal(dynamic apuestaInicial) {
    print("este es el apuestaInicial: $apuestaInicial");
    if (apuestaInicial == null) return "0";
    // Add totalApuesta to the initial bet
    int apuestaActual = totalApuesta + int.parse(apuestaInicial);
    return apuestaActual.toString();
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
      if (pusherController.jugadorLocal!.value.detalle!.first.es_turno != "1") {
        Get.snackbar("Por Favor Espera Tu Turno",
            "Para apostar por favor espera tu turno",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        topApuesta = 440;
        update(["apuesta"]);
        return;
      }
      print("llega linea 528");
      if (totalApuesta == apuestaMayor) {
        mostrarMensaje("Apuesta Ejecutada", call);
        recalcularSaldo();
        update(["mesaVerde"]);
        return;
      }
      mostrarMensaje("Apuesta Ejecutada", raise);
      recalcularSaldo();
      update(["mesaVerde"]);
      topApuesta = 440;
      update(["apuesta"]);
    }
  }

  asignarFichaLista(Ficha ficha) {
    listaApuestas.add(ficha);
  }

  quitarFichaLista(Ficha ficha) {
    if (listaApuestas.isNotEmpty) {
      for (var element in listaApuestas) {
        if (element.valor == ficha.valor) {
          print("llega linea 312");
          listaApuestas.remove(element);
          update(["apuesta"]);
          determinarTotales();
          update(["apuesta"]);

          return;
        }
      }
    }
  }

  limpiarFichaLista() {
    listaApuestas.clear();
    update(["apuesta"]);
    determinarTotales();
    update(["apuesta"]);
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
      print("llega linea 372");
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
      ficha.top = 715; // Reset position
      print("llega linea 390");

      if (listaApuestas.isNotEmpty) {
        print("llega linea 392");

        // Check if the chip exists in the bet list
        if (existeFichaValor(ficha) != -1) {
          print("llega linea 394");

          // Increase the chip count and remove from the list
          ficha.cantFichas++;
          quitarFichaLista(ficha);

          // Recalculate total bet
          totalApuesta -= ficha.valor; // Decrease the total bet amount
          determinarTotales();
          update(["apuesta"]); // Notify the UI about changes
        } else {
          print("llega linea 399");
          verificarMontoDescontar(ficha);
        }
      }
    }
  }

  movimientoFinalizado(DraggableDetails details, Ficha ficha) {
    // print("llega linea 769");
    // print("este es el ficha: ${ficha.toString()}");
    // print("este es el details: ${details.toString()}");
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

  void mostrarMensaje(
      String mensaje, Future<Requestapuesta> Function() funcion) async {
    // Show the dialog with a loading indicator until the function completes
    Get.dialog(
      AlertDialog(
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
              const CircularProgressIndicator(), // Loading spinner
              const SizedBox(
                height: 20,
              ),
              const Text(
                "Cargando...",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
    );

    try {
      // Execute the function passed to this method
      Requestapuesta response = await funcion();

      // Check for success or error response
      if (response.code != 200) {
        print("Code: ${response.code}");
        print("Error: ${response.message}");
        // If an error occurs, close the dialog and show the snackbar
        _closeDialogIfOpen();
        _showErrorFeedback(response.message);
      } else {
        limpiarFichaLista();
        determinarTotales();
        getInfoMesa();

        // If successful, update the dialog to show the success message and actions
        _closeDialogIfOpen();

        Get.dialog(
          AlertDialog(
            actions: [
              ElevatedButton(
                onPressed: () {
                  _closeDialogIfOpen();
                  getInfoMesa(); // Call GetInfoMesa
                },
                child: const Text("Cerrar"),
              ),
            ],
            backgroundColor: Colors.transparent,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            content: Center(
              child: Column(
                children: [
                  Image.asset('assets/images/logo_blanco.png', width: 300),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    response.message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
          barrierDismissible: true,
          barrierColor: Colors.black.withOpacity(0.8),
        );
      }
    } catch (e) {
      // Handle unexpected errors
      _closeDialogIfOpen();
      _showErrorFeedback("Ha ocurrido un error inesperado.");
    }
  }

  String getSuit(String palo) {
    final normalized = palo
        .trim()
        .toLowerCase()
        .replaceAll("á", "a")
        .replaceAll("é", "e")
        .replaceAll("í", "i")
        .replaceAll("ó", "o")
        .replaceAll("ú", "u");
    switch (normalized) {
      case "corazon":
      case "corazones":
      case "heart":
      case "hearts":
        return "♥";
      case "diamante":
      case "diamantes":
      case "diamond":
      case "diamonds":
        return "♦";
      case "pica":
      case "picas":
      case "spade":
      case "spades":
        return "♠";
      case "trebol":
      case "treboles":
      case "club":
      case "clubs":
        return "♣";
      default:
        return "";
    }
  }

  Future<Requestapuesta> _ejecutarAccionUnificada({
    required String accion,
    required String monto,
  }) {
    return repository.accion(
      mesa_id: partida!.mesaId.toString(),
      partida_id: partida!.id.toString(),
      jugador_id: pusherController.jugadorLocal?.value.id.toString(),
      accion: accion,
      monto: monto,
      metadata: const <String, dynamic>{},
    );
  }

  Future<Requestapuesta> allIn() async {
    String valor_ficha = totalFichas.toString();
    Requestapuesta requestapuesta = await _ejecutarAccionUnificada(
      accion: "all_in",
      monto: valor_ficha,
    );
    return requestapuesta;
  }

  Future<Requestapuesta> call() async {
    String valor_ficha = (apuestaMayor -
            (num.tryParse(pusherController
                    .jugadorLocal!.value.detalle!.first.apuesta) ??
                0))
        .toString();
    print(pusherController.jugadorLocal!.value.detalle!.first.apuesta);
    print(apuestaMayor);
    print(valor_ficha);
    Requestapuesta requestapuesta = await _ejecutarAccionUnificada(
      accion: "call",
      monto: valor_ficha,
    );
    if (requestapuesta.status == "success") {
      initializeTiempoTurno(partida!.tiempoTurno);
      _timer?.cancel();
    }
    getInfoMesa();
    return requestapuesta;
  }

  Future<Requestapuesta> fold() async {
    Requestapuesta requestapuesta = await _ejecutarAccionUnificada(
      accion: "fold",
      monto: "0",
    );
    if (requestapuesta.status == "success") {
      initializeTiempoTurno(partida!.tiempoTurno);
      _timer?.cancel();
    }
    getInfoMesa();

    return requestapuesta;
  }

  Future<Requestapuesta> check() async {
    Requestapuesta requestapuesta = await _ejecutarAccionUnificada(
      accion: "check",
      monto: "0",
    );
    if (requestapuesta.status == "success") {
      initializeTiempoTurno(partida!.tiempoTurno);
      _timer?.cancel();
    }
    getInfoMesa();

    return requestapuesta;
  }

  Future<Requestapuesta> raise() async {
    pauseTimer();
    // initializeTiempoTurno(partida!.tiempoTurno);
    // _timer!.cancel();
    String valor_ficha = (totalApuesta).toString();
    Requestapuesta requestapuesta = await _ejecutarAccionUnificada(
      accion: "raise",
      monto: valor_ficha,
    );
    if (requestapuesta.status == "success") {
      initializeTiempoTurno(partida!.tiempoTurno);
      _timer!.cancel();
    }
    getInfoMesa();
    print("requestapuesta: ${requestapuesta}");
    return requestapuesta;
  }

  MostrarMensajeGanador(String idGanador, bool esGanador, Jugador jugador) {
    Get.dialog(
      AlertDialog(
        actions: [
          ElevatedButton(
            onPressed: () {
              Get.back();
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
                esGanador
                    ? "Felicidades ${jugador.name}, has ganado la partida, tu saldo es de ${jugador.saldo}"
                    : "El ganador es el jugador ${jugador.name}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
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
}
