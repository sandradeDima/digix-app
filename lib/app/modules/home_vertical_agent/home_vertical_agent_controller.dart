import 'dart:async';
import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/AgentResponse.dart'
    as agent;
import 'package:com.dima.digixpoker/app/data/models/Carta.dart' as legacy_carta;
import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/Partida.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestApuesta.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestGenerico.dart';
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
import '../../global_controller/pusher_controller_agente.dart';

class HomeVerticalAgentController extends GetxController {
  final _storage = Get.find<FlutterSecureStorage>();
  final PusherControllerAgente _pusherAgent =
      Get.find<PusherControllerAgente>();
  final AgentGameState agentState = AgentGameState();
  final repository = Get.find<HomeRepository>();
  int? _localPlayerId;
  late agent.AgentResponse agentResponse;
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
  Set<String> accionesPermitidas = <String>{};
  Set<int> _ganadoresProcesados = <int>{};

  AgentGameState get pusherController => agentState;

  void mostrarAccionNoPermitida() {
    Get.snackbar(
      "Acción no disponible",
      "En este momento no puedes realizar esta acción",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  bool isActionAllowed(String action) {
    if (accionesPermitidas.isEmpty) return true;
    return accionesPermitidas.contains(action.toLowerCase());
  }

  bool get _esTurnoDelJugador =>
      agentState.jugadorLocal?.value.detalle?.first.es_turno == "1";

  bool canFold() => _esTurnoDelJugador && isActionAllowed('fold');

  bool canCheck() {
    if (!_esTurnoDelJugador || !isActionAllowed('check')) return false;
    final detalle = agentState.jugadorLocal?.value.detalle?.first;
    if (detalle == null) return false;
    final apuestaActual =
        int.tryParse(CalcularApuestaTotal(detalle.apuesta)) ?? 0;
    final saldoDisponible =
        int.tryParse(agentState.jugadorLocal?.value.saldo ?? "0") ?? 0;
    return apuestaActual == apuestaMayor &&
        saldoDisponible >= apuestaMayor &&
        totalFichas >= apuestaMayor;
  }

  bool canCall() {
    if (!_esTurnoDelJugador || !isActionAllowed('call')) return false;
    final detalle = agentState.jugadorLocal?.value.detalle?.first;
    if (detalle == null) return false;
    final apuestaActual =
        int.tryParse(CalcularApuestaTotal(detalle.apuesta)) ?? 0;
    final saldoDisponible =
        int.tryParse(agentState.jugadorLocal?.value.saldo ?? "0") ?? 0;
    if (apuestaMayor <= apuestaActual) return false;
    return saldoDisponible >= apuestaMayor && totalFichas >= apuestaMayor;
  }

  bool canRaise() {
    if (!_esTurnoDelJugador) return false;
    return isActionAllowed('raise');
  }

  bool canAllIn() {
    if (!_esTurnoDelJugador) return false;
    if (!(isActionAllowed('all_in') || isActionAllowed('raise'))) return false;
    return totalFichas > 0;
  }

  String? _lastEstadoPartida;
  String? _lastBoardStage;
  @override
  void onInit() async {
    print("se ejecuta onInit home vertical controller");
    super.onInit();
    String? storedJugadorId = await _storage.read(key: "jugador_id");
    if (storedJugadorId == null) {
      final storedJugadorData = await _storage.read(key: "jugador");
      if (storedJugadorData != null) {
        try {
          final decoded = json.decode(storedJugadorData);
          if (decoded is Map<String, dynamic> && decoded['id'] != null) {
            storedJugadorId = decoded['id'].toString();
          }
        } catch (_) {}
      }
    }
    print(
        "llega antes de storedJugadorId: ${storedJugadorId} ------------------------------------------------------");
    storedJugadorId ??= "1";
    final storedMesa = await _storage.read(key: "codigoMesa");
    print("storedMesa: ${storedMesa}");
    _localPlayerId = int.tryParse(storedJugadorId) ?? 1;
    agentResponse = _buildPlaceholderAgentResponse();
    _hydrateFromAgentResponse(agentResponse);
    String code = await getCodigoMesa();
    print("code: ${code}");
    await _pusherAgent.conectarCanal("channel-$code");
    //call emitir_evento_mesa_agente
    print("emitir evento mesa agente");
    String codigoMesa = storedMesa?.split("-").last ?? "1";
    print("codigoMesa: ${codigoMesa}");
    print("--------------------------------------------------------");
    await emitirEventoMesaAgente(codigoMesa);
    update(["mesaVerde"]);
    distribuirSaldoaFichas();
    recalcularSaldo();
    determinarTotales();
    update(["fichas"]);
  }

  Future<void> emitirEventoMesaAgente(String codigoMesa) async {
    print(
        "emitir evento mesa agente controller: ${codigoMesa} ------------------------------------------------------");
    final response = await repository.emitirEventoMesaAgente(codigoMesa);
    print("response: ${jsonEncode(response.toMap())}");
  }

  String demoAvatar(int i) => 'https://i.pravatar.cc/80?img=$i';

  agent.AgentResponse _buildPlaceholderAgentResponse() {
    final players = <agent.Jugador>[];

    agent.AgentResponse agentResponse = agent.AgentResponse(
      mesa: agent.Mesa(
        id: 1,
        mesa_id: "mesa-1",
        estado: "en_espera",
        modalidad: "Texas Hold'em",
        rondaActual: "preflop",
        boteTotal: 0,
        tiempoTurno: 30,
        smallBlind: 5,
        bigBlind: 10,
      ),
      partida: agent.Partida(
        id: 1,
        mesa_id: 1,
        estado_partida: "en_espera",
        rondaActual: "preflop",
        jugadores: players,
        cartasComunitarias: agent.CartasComunitarias(
          ronda_actual: "preflop",
          flop: const <agent.Carta>[],
          turn: const <agent.Carta>[],
          river: const <agent.Carta>[],
        ),
        pozos: const <agent.Pozo>[],
        ganadores: const <agent.Ganador>[],
        turno_actual: agent.TurnoActual(
            fase: "preflop", acciones_permitidas: const <String>[]),
        estado: "esperando_jugadores",
      ),
    );
    print("agentResponse: ${jsonEncode(agentResponse.toMap())}");
    return agentResponse;
  }

  void _hydrateFromAgentResponse(agent.AgentResponse response) {
    accionesPermitidas = response.partida.turno_actual.acciones_permitidas
        .map((accion) => accion.toLowerCase())
        .toSet();
    final estadoPartidaRaw = response.partida.estado_partida;
    final estadoPartida = estadoPartidaRaw.toLowerCase();
    agentState.en_espera.value = estadoPartida == "en_espera";
    agentState.ronda_finalizada.value = estadoPartida == "esperando_ganador";
    agentState.esperando_dealer.value = estadoPartida == "esperando_dealer" ||
        estadoPartida == "esperando_croupier" ||
        estadoPartida == "esperando_coupier";
    if (!agentState.nueva_ronda_iniciando.value) {
      agentState.countdown_ronda.value = 5;
    }

    montoBote = response.mesa.boteTotal.toString();
    ronda = response.partida.rondaActual;
    initializeTiempoTurno(response.mesa.tiempoTurno.toString());

    final Map<int, String> estados = {};
    final jugadoresLegacy = response.partida.jugadores.map((jugador) {
      estados[jugador.id] = jugador.estado_jugador.toLowerCase();
      return _convertJugador(jugador, response.partida.id);
    }).toList();

    final localPlayer = jugadoresLegacy.firstWhere(
      (jugador) => jugador.id == _localPlayerId,
      orElse: () => jugadoresLegacy.isNotEmpty
          ? jugadoresLegacy.first
          : Jugador.fromMap({
              "id": 0,
              "name": "Invitado",
              "username": "guest",
              "email": "guest@example.com",
              "saldo": "0",
              "profile_photo_path": "https://i.pravatar.cc/80?img=1",
              "detalle": [
                {
                  "id": 0,
                  "partida_id": response.partida.id,
                  "user_id": 0,
                  "is_dealer": 0,
                  "is_small_blind": 0,
                  "is_big_blind": 0,
                  "monto_apuesta": "0",
                  "posicion_jugador_en_silla": "1",
                  "apuesta": "0",
                  "cartas": [],
                  "es_turno": "0",
                  "time_banks_restantes": 0,
                }
              ]
            }),
    );

    _assignPlayersToState(jugadoresLegacy, localPlayer, estados);

    agentState.datosOk.value =
        (localPlayer.detalle?.first.cartas?.isNotEmpty ?? false);
    agentState.jugador_retirado.value =
        (estados[_localPlayerId] ?? "") == "retirado";

    totalFichas = int.tryParse(localPlayer.saldo) ?? 0;
    timeBanksRestantes = localPlayer.detalle?.first.time_banks_restantes ?? 0;

    partida = _convertPartida(response);

    agentState.cartas_comunitarias = [
      ...response.partida.cartasComunitarias.flop.map(_convertCarta),
      ...response.partida.cartasComunitarias.turn.map(_convertCarta),
      ...response.partida.cartasComunitarias.river.map(_convertCarta),
    ];

    final avatarMap = {
      for (final jugador in jugadoresLegacy)
        jugador.id: jugador.profilePhotoPath
    };
    sidePots.assignAll(
      response.partida.pozos.map((pozo) {
        final avatars = pozo.jugadoresElegibles
            .map((elig) => avatarMap[elig.user_id] ?? "")
            .where((path) => path.isNotEmpty)
            .take(2)
            .toList();
        return SidePot(pozo.monto, avatars);
      }).toList(),
    );

    _updateApuestaMayor(jugadoresLegacy);
  }

  Future<void> applyAgentResponse(agent.AgentResponse response) async {
    final previousEstado = _lastEstadoPartida;
    final previousBoardStage = _lastBoardStage;
    final currentBoardStage =
        response.partida.cartasComunitarias.ronda_actual.toLowerCase();

    agentResponse = response;
    _hydrateFromAgentResponse(response);

    await _handleCommunityStageChange(previousBoardStage, currentBoardStage);
    _lastBoardStage = currentBoardStage;

    final currentEstado = response.partida.estado_partida.toLowerCase();

    if (currentEstado == "finalizada" &&
        response.partida.ganadores.isNotEmpty) {
      final ids = response.partida.ganadores.map((g) => g.user_id).toSet();
      if (ids.isNotEmpty && !_ganadoresProcesados.containsAll(ids)) {
        _ganadoresProcesados = ids;
        _mostrarGanadores(response.partida.ganadores, agentState.jugadores);
      }
    } else if (currentEstado != "finalizada") {
      _ganadoresProcesados.clear();
    }

    if (previousEstado == "finalizada" && currentEstado == "activa") {
      startNewRoundCountdown();
    } else if (currentEstado != "activa") {
      agentState.nueva_ronda_iniciando.value = false;
    }
    _lastEstadoPartida = currentEstado;

    if (agentState.en_espera.isTrue ||
        agentState.esperando_dealer.isTrue ||
        agentState.ronda_finalizada.isTrue) {
      pauseTimer();
    } else if (agentState.jugadorLocal?.value.detalle?.first.es_turno == "1") {
      startTimer();
    } else {
      pauseTimer();
    }

    distribuirSaldoaFichas();
    recalcularSaldo();
    determinarTotales();
    update(["juego", "mesaGeneral", "mesaVerde", "apuesta", "fichas", "pots"]);
  }

  Jugador _convertJugador(agent.Jugador jugador, int partidaId) {
    final detalle = Detalle(
      id: jugador.id,
      partidaId: partidaId,
      userId: jugador.id,
      isDealer: jugador.is_dealer ? 1 : 0,
      isSmallBlind: jugador.is_small_blind ? 1 : 0,
      isBigBlind: jugador.is_big_blind ? 1 : 0,
      montoApuesta: jugador.apuesta_partida.toString(),
      posicionJugadorEnSilla: jugador.posicion_silla.toString(),
      apuesta: jugador.apuesta_ronda.toString(),
      cartas: jugador.cartas_privadas.map(_convertCarta).toList(),
      es_turno: jugador.es_turno ? "1" : "0",
      time_banks_restantes: jugador.time_banks_restantes,
    );

    return Jugador(
      id: jugador.id,
      name: jugador.name,
      username: jugador.username,
      email: jugador.email,
      saldo: jugador.saldo.toString(),
      profilePhotoPath: jugador.avatar,
      detalle: [detalle],
    );
  }

  legacy_carta.Carta _convertCarta(agent.Carta carta) =>
      legacy_carta.Carta(valor: carta.valor, palo: carta.palo);

  Partida _convertPartida(agent.AgentResponse response) {
    final partidaAgent = response.partida;
    return Partida(
      id: partidaAgent.id,
      codigo: response.mesa.mesa_id,
      montoTotalBote: response.mesa.boteTotal.toString(),
      estadoPartida: partidaAgent.estado_partida,
      mesaId: partidaAgent.mesa_id,
      tipoPoker: response.mesa.modalidad,
      estadoJuego: partidaAgent.estado,
      nombreMesa: response.mesa.mesa_id,
      tiempoTurno: response.mesa.tiempoTurno.toString(),
      timeBank: 0,
      maxTimeBank: 0,
    );
  }

  void _mostrarGanadores(
      List<agent.Ganador> ganadores, List<Jugador> jugadores) {
    if (ganadores.isEmpty) return;
    final jugadoresPorId = {
      for (final jugador in jugadores) jugador.id: jugador,
    };
    final tiles = ganadores
        .map((ganador) => _ganadorTile(ganador, jugadoresPorId))
        .toList();

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B1B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xffF6B630), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/logo_blanco.png', width: 160),
              const SizedBox(height: 16),
              const Text(
                'Ganadores de la ronda',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ...tiles,
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xffF6B630),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text('Aceptar'),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.8),
    );
  }

  Widget _ganadorTile(agent.Ganador ganador, Map<int, Jugador> jugadoresPorId) {
    final jugador = jugadoresPorId[ganador.user_id];
    final esLocal = ganador.user_id == _localPlayerId;
    final cartas = ganador.cartas_finales.map(_formatCarta).toList();
    final cartasTexto =
        cartas.isEmpty ? 'Sin cartas registradas' : cartas.join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: esLocal
            ? const Color(0xff4dd61d).withOpacity(0.18)
            : Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: esLocal ? const Color(0xff4dd61d) : Colors.white24,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            jugador?.name ?? 'Jugador ${ganador.user_id}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: esLocal ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pozo ${ganador.pot_id} • ${ganador.jugada.replaceAll('_', ' ')}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Monto ganado: \$${ganador.monto_ganado}',
            style: const TextStyle(
              color: Color(0xffF6B630),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (cartas.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Cartas: $cartasTexto',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatCarta(agent.Carta carta) =>
      '${carta.valor.toUpperCase()} de ${carta.palo}';

  Future<void> _handleCommunityStageChange(
      String? previousStage, String currentStage) async {
    final stage = currentStage.toLowerCase();
    if (stage.isEmpty) {
      return;
    }

    final stageOrder = {"preflop": 0, "flop": 1, "turn": 2, "river": 3};
    final prev = previousStage?.toLowerCase() ?? "preflop";
    final currentIndex = stageOrder[stage];
    if (currentIndex == null) {
      return;
    }
    final previousIndex = stageOrder[prev] ?? 0;

    if (currentIndex == 0) {
      resetAllCards();
      setAllCardsToFalse();
      return;
    }

    if (previousIndex >= currentIndex) {
      return;
    }

    if (previousIndex < 1 && currentIndex >= 1) {
      await flipCardsInSequence([0, 1, 2]);
    }
    if (previousIndex < 2 && currentIndex >= 2) {
      await flipNewCards([3]);
    }
    if (previousIndex < 3 && currentIndex >= 3) {
      await flipNewCards([4]);
    }
  }

  void _assignPlayersToState(List<Jugador> jugadoresLegacy, Jugador localPlayer,
      Map<int, String> estados) {
    final posicionLocal = _seatForPlayer(localPlayer);
    final ordered =
        _ordenarSegunUsuario(jugadoresLegacy, posicionLocal, localPlayer);

    agentState.clearPlayers();
    agentState.setEstados(estados);
    agentState.jugadores = ordered;
    agentState.jugadorLocal = localPlayer.obs;

    final localId = localPlayer.id;
    for (final jugador in ordered) {
      final seatOriginal = _seatForPlayer(jugador);
      int seatTransformado;
      if (seatOriginal > posicionLocal) {
        seatTransformado = seatOriginal - posicionLocal;
      } else if (seatOriginal < posicionLocal) {
        seatTransformado = 9 - (posicionLocal - seatOriginal);
      } else {
        seatTransformado = 9;
      }
      agentState.asignarSilla(jugador, seatTransformado.toString());
      if (jugador.id == localId) {
        agentState.jugadorLocal = jugador.obs;
      }
    }
    agentState.jugadorLocal?.refresh();
  }

  List<Jugador> _ordenarSegunUsuario(
      List<Jugador> jugadores, int posicionLocal, Jugador jugadorLocal) {
    final menores = jugadores
        .where((jugador) =>
            jugador.id != jugadorLocal.id &&
            _seatForPlayer(jugador) < posicionLocal)
        .toList()
      ..sort((a, b) => _seatForPlayer(a).compareTo(_seatForPlayer(b)));

    final mayores = jugadores
        .where((jugador) =>
            jugador.id != jugadorLocal.id &&
            _seatForPlayer(jugador) > posicionLocal)
        .toList()
      ..sort((a, b) => _seatForPlayer(a).compareTo(_seatForPlayer(b)));

    return [...mayores, jugadorLocal, ...menores];
  }

  int _seatForPlayer(Jugador jugador) {
    final rawSeat =
        int.tryParse(jugador.detalle?.first.posicionJugadorEnSilla ?? "0") ?? 0;
    if (rawSeat <= 0) {
      return 1;
    }
    return rawSeat;
  }

  void _updateApuestaMayor(List<Jugador> jugadores) {
    int mayor = 0;
    for (final jugador in jugadores) {
      final detalle = jugador.detalle?.first;
      if (detalle == null) continue;
      final apuesta = int.tryParse(detalle.apuesta) ?? 0;
      if (apuesta > mayor) {
        mayor = apuesta;
      }
    }
    apuestaMayor = mayor;
  }

  void handleUsuarioLogueado(Map<String, dynamic> payload) {
    print('[handleUsuarioLogueado] payload: ${jsonEncode(payload)}');
    final jugadoresData =
        (payload['jugadores_en_mesa'] as List<dynamic>? ?? <dynamic>[]);
    print('[handleUsuarioLogueado] jugadoresData.length=${jugadoresData.length}');
    final jugadores = jugadoresData
        .map((data) => _mapLoggedPlayer(data))
        .whereType<Jugador>()
        .toList();
    print('[handleUsuarioLogueado] parsed jugadores: count=${jugadores.length} ids=${jugadores.map((j) => j.id).toList()}');

    final estados = <int, String>{};
    for (final raw in jugadoresData) {
      if (raw is Map<String, dynamic>) {
        final id = _safeInt(raw['id']);
        estados[id] = _safeString(raw['estado_jugador']).toLowerCase();
      }
    }
    print('[handleUsuarioLogueado] estados=$estados');

    if (jugadores.isEmpty) {
      print('[handleUsuarioLogueado] jugadores empty -> clearing state');
      agentState.clearPlayers();
      agentState.setEstados(estados);
      agentState.jugadorLocal = null;
      totalFichas = 0;
      accionesPermitidas = <String>{};
      agentState.en_espera.value = true;
      agentState.datosOk.value = false;
      agentState.esperando_dealer.value = false;
      agentState.jugador_retirado.value = false;
      agentState.nueva_ronda_iniciando.value = false;
      distribuirSaldoaFichas();
      determinarTotales();
      update(["juego", "mesaGeneral", "mesaVerde", "fichas"]);
      return;
    }

    final candidateIds = <int?>[
      _localPlayerId,
      _safeInt(payload['jugador_id']),
      _safeInt(payload['user_id']),
      _safeInt(payload['userId']),
      _safeInt(payload['usuario_id']),
    ];
    print('[handleUsuarioLogueado] candidateIds=$candidateIds');

    final localId = candidateIds.firstWhere(
      (id) => id != null && id > 0,
      orElse: () => jugadores.first.id,
    )!;
    print('[handleUsuarioLogueado] chosen localId=$localId');

    final localPlayer = jugadores.firstWhere(
      (jugador) => jugador.id == localId,
      orElse: () => jugadores.first,
    );
    print('[handleUsuarioLogueado] localPlayer.id=${localPlayer.id} seat=${localPlayer.detalle?.first.posicionJugadorEnSilla} saldo=${localPlayer.saldo}');
    _localPlayerId = localPlayer.id;

    _assignPlayersToState(jugadores, localPlayer, estados);
    print('[handleUsuarioLogueado] assigned jugadorLocal id=${agentState.jugadorLocal?.value.id} seat=${agentState.jugadorLocal?.value.detalle?.first.posicionJugadorEnSilla}');

    final local = agentState.jugadorLocal?.value;
    totalFichas = local != null ? int.tryParse(local.saldo) ?? 0 : 0;
    accionesPermitidas = <String>{};
    print('[handleUsuarioLogueado] totalFichas=$totalFichas accionesPermitidas=$accionesPermitidas');

    agentState.en_espera.value = true;
    agentState.datosOk.value =
        (local?.detalle?.first.cartas?.isNotEmpty ?? false);
    agentState.esperando_dealer.value = false;
    agentState.jugador_retirado.value =
        (estados[local?.id ?? _localPlayerId ?? 0] ?? "") == "retirado";
    agentState.nueva_ronda_iniciando.value = false;
    print('[handleUsuarioLogueado] flags -> en_espera=${agentState.en_espera.value} datosOk=${agentState.datosOk.value} esperando_dealer=${agentState.esperando_dealer.value} retirado=${agentState.jugador_retirado.value} nueva_ronda=${agentState.nueva_ronda_iniciando.value}');

    final mesaActual = agentResponse.mesa;
    final mesaId = _safeInt(payload['mesa_id'], mesaActual.id);
    final estadoMesa = payload['estado_mesa']?.toString() ?? mesaActual.estado;
    print('[handleUsuarioLogueado] mesaId=$mesaId estadoMesa=$estadoMesa mesaActual.id=${mesaActual.id}');

    final agentPlayers =
        jugadoresData.map((data) => _mapLoggedPlayerAgent(data)).toList();
    print('[handleUsuarioLogueado] agentPlayers count=${agentPlayers.length}');

    agentResponse = agent.AgentResponse(
      mesa: agent.Mesa(
        id: mesaId,
        mesa_id: mesaActual.mesa_id,
        estado: estadoMesa,
        modalidad: mesaActual.modalidad,
        rondaActual: mesaActual.rondaActual,
        boteTotal: mesaActual.boteTotal,
        tiempoTurno: mesaActual.tiempoTurno,
        smallBlind: mesaActual.smallBlind,
        bigBlind: mesaActual.bigBlind,
      ),
      partida: agent.Partida(
        id: agentResponse.partida.id,
        mesa_id: mesaId,
        estado_partida: "en_espera",
        rondaActual: agentResponse.partida.rondaActual,
        jugadores: agentPlayers,
        cartasComunitarias: agentResponse.partida.cartasComunitarias,
        pozos: const <agent.Pozo>[],
        ganadores: const <agent.Ganador>[],
        turno_actual: agent.TurnoActual(
          jugador_id: null,
          fase: "preflop",
          acciones_permitidas: const <String>[],
        ),
        estado: "esperando_jugadores",
      ),
    );

    distribuirSaldoaFichas();
    determinarTotales();
    update(["juego", "mesaGeneral", "mesaVerde", "fichas"]);
    print('[handleUsuarioLogueado] end -> state updated');
  }

  Jugador? _mapLoggedPlayer(dynamic data) {
    if (data is! Map<String, dynamic>) return null;
    final id = _safeInt(data['id']);
    final posicion = _normalizeSeat(data['posicion_silla']);
    final detalle = Detalle(
      id: id,
      partidaId: partida?.id ?? 0,
      userId: id,
      isDealer: 0,
      isSmallBlind: 0,
      isBigBlind: 0,
      montoApuesta: "0",
      posicionJugadorEnSilla: posicion.toString(),
      apuesta: "0",
      cartas: const [],
      es_turno: "0",
      time_banks_restantes: 0,
    );
    return Jugador(
      id: id,
      name: _safeString(data['username'], fallback: 'Jugador $id'),
      username: _safeString(data['username'], fallback: 'jugador$id'),
      email: _safeString(data['email']),
      saldo: _safeInt(data['saldo']).toString(),
      profilePhotoPath: _safeString(data['avatar']),
      detalle: [detalle],
    );
  }

  agent.Jugador _mapLoggedPlayerAgent(dynamic data) {
    if (data is! Map<String, dynamic>) {
      return agent.Jugador(
        id: 0,
        name: '',
        username: '',
        email: '',
        saldo: 0,
        avatar: '',
        estado_jugador: '',
        posicion_silla: 0,
        is_dealer: false,
        is_small_blind: false,
        is_big_blind: false,
        apuesta_ronda: 0,
        apuesta_partida: 0,
        cartas_privadas: const <agent.Carta>[],
        es_turno: false,
        time_banks_restantes: 0,
      );
    }
    return agent.Jugador(
      id: _safeInt(data['id']),
      name: _safeString(data['username']),
      username: _safeString(data['username']),
      email: _safeString(data['email']),
      saldo: _safeInt(data['saldo']),
      avatar: _safeString(data['avatar']),
      estado_jugador: _safeString(data['estado_jugador']),
      posicion_silla: _normalizeSeat(data['posicion_silla']),
      is_dealer: false,
      is_small_blind: false,
      is_big_blind: false,
      apuesta_ronda: 0,
      apuesta_partida: 0,
      cartas_privadas: const <agent.Carta>[],
      es_turno: false,
      time_banks_restantes: 0,
    );
  }

  int _safeInt(dynamic value, [int fallback = 0]) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  String _safeString(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }

  int _normalizeSeat(dynamic value) {
    final seat = _safeInt(value);
    if (seat <= 0) {
      return seat + 1;
    }
    return seat;
  }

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
    agentState.nueva_ronda_iniciando.value = true;
    agentState.countdown_ronda.value = 5;

    Timer.periodic(Duration(seconds: 1), (timer) {
      if (agentState.countdown_ronda.value > 1) {
        agentState.countdown_ronda.value--;
      } else {
        timer.cancel();
        agentState.nueva_ronda_iniciando.value = false;
        agentState.countdown_ronda.value = 5; // Reset for next time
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
      RequestGenerico request =
          await repository.usarTimeBank(partida!.id.toString());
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
    _hydrateFromAgentResponse(agentResponse);
    recalcularSaldo();
    update(["mesaGeneral"]);
  }

  void recalcularSaldo() {
    totalFichas = (agentState.jugadorLocal != null)
        ? int.parse(agentState.jugadorLocal!.value.saldo)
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
    //agentState.pusher.disconnect();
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
      if (agentState.jugadorLocal!.value.detalle!.first.es_turno != "1") {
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
        mostrarMensaje("Apuesta Ejecutada", call, puedeEjecutar: canCall);
        recalcularSaldo();
        update(["mesaVerde"]);
        return;
      }
      mostrarMensaje("Apuesta Ejecutada", raise, puedeEjecutar: canRaise);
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
    String mensaje,
    Future<Requestapuesta> Function() funcion, {
    bool Function()? puedeEjecutar,
  }) async {
    if (puedeEjecutar != null && !puedeEjecutar()) {
      mostrarAccionNoPermitida();
      return;
    }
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
        Get.back();
        Get.snackbar(
          "Error",
          response.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
        limpiarFichaLista();
        determinarTotales();
        getInfoMesa();

        // If successful, update the dialog to show the success message and actions
        Get.back();

        Get.dialog(
          AlertDialog(
            actions: [
              ElevatedButton(
                onPressed: () {
                  Get.back();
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
          barrierDismissible: false,
          barrierColor: Colors.black.withOpacity(0.8),
        );
      }
    } catch (e) {
      // Handle unexpected errors
      Get.back();
      Get.snackbar(
        "Error",
        "Ha ocurrido un error inesperado.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String getSuit(String palo) {
    print(
        "palo ---------------------------------------------------------: $palo");
    switch (palo) {
      case "corazon":
        return "♥";
      case "diamante":
        return "♦";
      case "pica":
        return "♠";
      case "trebol":
        return "♣";
      default:
        return "";
    }
  }

  Future<Requestapuesta> allIn() async {
    String PartidaId = partida!.id.toString();
    String RondaId = ronda!;
    String valor_ficha = totalFichas.toString();
    String accion_jugador = "all_in";
    Requestapuesta requestapuesta = await repository.apostar(
        valor_ficha, PartidaId, RondaId, accion_jugador);
    return requestapuesta;
  }

  Future<Requestapuesta> call() async {
    initializeTiempoTurno(partida!.tiempoTurno);
    _timer!.cancel();
    String PartidaId = partida!.id.toString();
    String RondaId = ronda!;
    String valor_ficha = (apuestaMayor -
            (num.tryParse(
                    agentState.jugadorLocal!.value.detalle!.first.apuesta) ??
                0))
        .toString();
    print(agentState.jugadorLocal!.value.detalle!.first.apuesta);
    print(apuestaMayor);
    print(valor_ficha);
    String accion_jugador = "igualar";
    Requestapuesta requestapuesta = await repository.apostar(
        valor_ficha, PartidaId, RondaId, accion_jugador);
    getInfoMesa();
    return requestapuesta;
  }

  Future<Requestapuesta> fold() async {
    initializeTiempoTurno(partida!.tiempoTurno);
    _timer!.cancel();
    String PartidaId = partida!.id.toString();
    String RondaId = ronda!;
    String valor_ficha = totalFichas.toString();
    String accion_jugador = "retirarse";
    Requestapuesta requestapuesta = await repository.apostar(
        valor_ficha, PartidaId, RondaId, accion_jugador);
    getInfoMesa();

    return requestapuesta;
  }

  Future<Requestapuesta> check() async {
    initializeTiempoTurno(partida!.tiempoTurno);
    _timer!.cancel();

    String PartidaId = partida!.id.toString();
    String RondaId = ronda!;
    String valor_ficha = "0";
    String accion_jugador = "pasar";
    Requestapuesta requestapuesta = await repository.apostar(
        valor_ficha, PartidaId, RondaId, accion_jugador);
    getInfoMesa();

    return requestapuesta;
  }

  Future<Requestapuesta> raise() async {
    pauseTimer();
    // initializeTiempoTurno(partida!.tiempoTurno);
    // _timer!.cancel();
    String PartidaId = partida!.id.toString();
    String RondaId = ronda!;
    String valor_ficha = (totalApuesta).toString();
    String accion_jugador = "subir";
    Requestapuesta requestapuesta = await repository.apostar(
        valor_ficha, PartidaId, RondaId, accion_jugador);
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

class AgentGameState {
  final en_espera = false.obs;
  final ronda_finalizada = false.obs;
  final datosOk = false.obs;
  final esperando_dealer = false.obs;
  final jugador_retirado = false.obs;
  final nueva_ronda_iniciando = false.obs;
  final countdown_ronda = 5.obs;

  Rx<Jugador>? jugador1;
  Rx<Jugador>? jugador2;
  Rx<Jugador>? jugador3;
  Rx<Jugador>? jugador4;
  Rx<Jugador>? jugador5;
  Rx<Jugador>? jugador6;
  Rx<Jugador>? jugador7;
  Rx<Jugador>? jugador8;
  Rx<Jugador>? jugador9;
  Rx<Jugador>? jugadorLocal;

  List<Jugador> jugadores = [];
  List<legacy_carta.Carta> cartas_comunitarias = [];
  Map<int, String> estadosJugadores = {};

  void clearPlayers() {
    jugador1 = null;
    jugador2 = null;
    jugador3 = null;
    jugador4 = null;
    jugador5 = null;
    jugador6 = null;
    jugador7 = null;
    jugador8 = null;
    jugador9 = null;
    jugadores = [];
    jugadorLocal = null;
    estadosJugadores = {};
  }

  void asignarSilla(Jugador jugador, String silla) {
    switch (silla) {
      case "1":
        jugador1 = jugador.obs;
        break;
      case "2":
        jugador2 = jugador.obs;
        break;
      case "3":
        jugador3 = jugador.obs;
        break;
      case "4":
        jugador4 = jugador.obs;
        break;
      case "5":
        jugador5 = jugador.obs;
        break;
      case "6":
        jugador6 = jugador.obs;
        break;
      case "7":
        jugador7 = jugador.obs;
        break;
      case "8":
        jugador8 = jugador.obs;
        break;
      case "9":
        jugador9 = jugador.obs;
        break;
    }
  }

  void setEstados(Map<int, String> estados) =>
      estadosJugadores = Map<int, String>.from(estados);
}
