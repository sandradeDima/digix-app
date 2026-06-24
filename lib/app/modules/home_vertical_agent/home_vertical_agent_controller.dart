import 'dart:async';
import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/AgentResponse.dart'
    as agent;
import 'package:com.dima.digixpoker/app/data/models/Carta.dart' as legacy_carta;
import 'package:com.dima.digixpoker/app/data/models/Jugador.dart';
import 'package:com.dima.digixpoker/app/data/models/Partida.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestApuesta.dart';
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
  Timer? _readyPhaseTimer;
  Timer? _actionLoadingFailSafeTimer;
  bool _readyPhaseResolveInFlight = false;
  bool _readyPhaseReadyInFlight = false;
  bool _accionConLoadingEnCurso = false;
  DateTime? _lastReadyResolveAt;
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
  Future<void> _communityCardQueue = Future<void>.value();
  int _lastCommunityVisibleTarget = 0;
  static const Duration _communityFlipDelay = Duration(milliseconds: 220);

  void setAllCardsToFalse() {
    for (int i = 0; i < 5; i++) {
      flippedCards[i] = false;
    }
    _lastCommunityVisibleTarget = 0;
    update(["mesaGeneral"]);
  }

  bool _isValidCommunityCardIndex(int index) {
    return index >= 0 && index < flippedCards.length;
  }

  Future<void> _enqueueCommunityCardTask(Future<void> Function() task) {
    _communityCardQueue = _communityCardQueue.then((_) async {
      await task();
    }).catchError((error, stackTrace) {
      debugPrint('[community-cards] queue error: $error');
      debugPrintStack(stackTrace: stackTrace);
    });
    return _communityCardQueue;
  }

  Future<void> _toggleCardIfNeeded(
    int index, {
    required bool shouldBeVisible,
    required bool animated,
  }) async {
    if (!_isValidCommunityCardIndex(index)) return;
    final currentlyVisible = flippedCards[index];
    if (currentlyVisible == shouldBeVisible) return;

    try {
      flipCardControllers[index].flipcard();
      flippedCards[index] = shouldBeVisible;
      update(["mesaGeneral"]);
      if (animated) {
        await Future.delayed(_communityFlipDelay);
      }
    } catch (error, stackTrace) {
      debugPrint(
          '[community-cards] flip failed index=$index target=$shouldBeVisible error=$error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  int _visibleCardsFromStage(String stage) {
    switch (_normalizeStage(stage)) {
      case 'preflop':
        return 0;
      case 'flop':
        return 3;
      case 'turn':
        return 4;
      case 'river':
        return 5;
      default:
        return 0;
    }
  }

  String _normalizeStage(String stage) {
    final normalized = stage
        .toLowerCase()
        .trim()
        .replaceAll("_", "")
        .replaceAll("-", "")
        .replaceAll(" ", "");
    switch (normalized) {
      case "1":
      case "preflop":
      case "preflopronda":
      case "ronda1":
        return "preflop";
      case "2":
      case "flop":
      case "ronda2":
        return "flop";
      case "3":
      case "turn":
      case "ronda3":
        return "turn";
      case "4":
      case "river":
      case "ronda4":
      case "showdown":
        return "river";
      default:
        return "";
    }
  }

  String _resolveCommunityStage(agent.AgentResponse response) {
    final candidates = <String>[
      response.partida.rondaActual,
      response.partida.cartasComunitarias.ronda_actual,
      response.mesa.rondaActual,
    ];
    for (final raw in candidates) {
      final normalized = _normalizeStage(raw);
      if (normalized.isNotEmpty) {
        return normalized;
      }
    }
    return "";
  }

  int _visibleCardsFromPayload(agent.CartasComunitarias cartasComunitarias) {
    final totalVisible = cartasComunitarias.flop.length +
        cartasComunitarias.turn.length +
        cartasComunitarias.river.length;
    return totalVisible.clamp(0, 5);
  }

  Future<void> _syncCommunityCardsToTarget(
    int visibleCards, {
    required bool animateReveals,
  }) async {
    final target = visibleCards.clamp(0, 5);
    await _enqueueCommunityCardTask(() async {
      for (int i = flippedCards.length - 1; i >= target; i--) {
        await _toggleCardIfNeeded(
          i,
          shouldBeVisible: false,
          animated: false,
        );
      }
      for (int i = 0; i < target; i++) {
        await _toggleCardIfNeeded(
          i,
          shouldBeVisible: true,
          animated: animateReveals,
        );
      }
      update(["mesaGeneral"]);
    });
  }

  Future<void> _syncCommunityCardsFromServer(
      agent.CartasComunitarias cartasComunitarias, String currentStage) async {
    final stage = _normalizeStage(currentStage);
    final knownStages = <String>{"preflop", "flop", "turn", "river"};
    final bool stageKnown = knownStages.contains(stage);
    final stageVisible = _visibleCardsFromStage(stage);
    final payloadVisible = _visibleCardsFromPayload(cartasComunitarias);
    final targetVisible = stageKnown ? stageVisible : payloadVisible;
    final animateReveals = targetVisible > _lastCommunityVisibleTarget;

    debugPrint(
      '[community-cards] stage=$stage stageKnown=$stageKnown stageVisible=$stageVisible payloadVisible=$payloadVisible targetVisible=$targetVisible animate=$animateReveals',
    );

    _lastCommunityVisibleTarget = targetVisible;
    await _syncCommunityCardsToTarget(
      targetVisible,
      animateReveals: animateReveals,
    );
  }

  // Reset all cards to their original back state (showing black texture)
  void resetAllCards() {
    _lastCommunityVisibleTarget = 0;
    unawaited(_syncCommunityCardsToTarget(0, animateReveals: false));
  }

  // Reset specific cards to their original back state (showing black texture)
  void resetSpecificCards(List<int> cardIndices) {
    unawaited(_enqueueCommunityCardTask(() async {
      for (final i in cardIndices.reversed) {
        await _toggleCardIfNeeded(
          i,
          shouldBeVisible: false,
          animated: false,
        );
      }
      update(["mesaGeneral"]);
    }));
  }

  // Flip specific cards in sequence.
  Future<void> flipCardsInSequence(List<int> cardIndices) async {
    int target = 0;
    for (final i in cardIndices) {
      if (_isValidCommunityCardIndex(i) && i + 1 > target) {
        target = i + 1;
      }
    }
    if (target == 0) return;
    await _syncCommunityCardsToTarget(target, animateReveals: true);
  }

  // Flip only the cards that aren't already flipped (for turn/river events)
  Future<void> flipNewCards(List<int> cardIndices) async {
    int target = 0;
    for (final i in cardIndices) {
      if (_isValidCommunityCardIndex(i) && i + 1 > target) {
        target = i + 1;
      }
    }
    if (target == 0) return;
    await _syncCommunityCardsToTarget(target, animateReveals: true);
  }

// helper for demo only
  void flipCard(int index) {
    if (!_isValidCommunityCardIndex(index)) return;
    unawaited(_enqueueCommunityCardTask(() async {
      await _toggleCardIfNeeded(
        index,
        shouldBeVisible: true,
        animated: true,
      );
    }));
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
  Set<String> _ganadoresProcesados = <String>{};
  List<agent.Ganador> _ultimosGanadoresMostrables = <agent.Ganador>[];
  List<agent.Pozo> _ultimosPozosGanadores = <agent.Pozo>[];
  bool _dialogoShowdownVisible = false;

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

  void _closeDialogIfOpen() {
    if (Get.isDialogOpen != true) {
      return;
    }

    try {
      Get.back(closeOverlays: true);
      if (Get.isDialogOpen != true) {
        return;
      }
    } catch (_) {
      // fallback to navigator-based close
    }

    final contexts = <BuildContext?>[
      Get.overlayContext,
      Get.key.currentContext,
      Get.context,
    ];

    for (final ctx in contexts) {
      if (ctx == null) continue;
      try {
        final navigator = Navigator.of(ctx, rootNavigator: true);
        if (navigator.canPop()) {
          navigator.pop();
          return;
        }
      } catch (_) {
        // try next context fallback
      }
    }

    debugPrint(
        "[HomeVerticalAgentController] _closeDialogIfOpen: no navigator available");
  }

  void _cancelActionLoadingFailSafeTimer() {
    _actionLoadingFailSafeTimer?.cancel();
    _actionLoadingFailSafeTimer = null;
  }

  void _mostrarDialogoCargaAccion() {
    if (_accionConLoadingEnCurso) {
      debugPrint(
          "[action-flow] loading dialog already visible, skipping duplicate open");
      return;
    }
    _accionConLoadingEnCurso = true;
    _cancelActionLoadingFailSafeTimer();
    _actionLoadingFailSafeTimer = Timer(const Duration(seconds: 35), () {
      if (!_accionConLoadingEnCurso) return;
      debugPrint(
          "[action-flow] loading timeout reached, closing stale loading dialog");
      _cerrarDialogoCargaAccion();
      if (Get.overlayContext != null) {
        Get.snackbar(
          "Sincronizando",
          "La acción fue enviada. Actualizando estado de la mesa...",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          colorText: Colors.white,
        );
      }
    });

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
              const CircularProgressIndicator(),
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
  }

  void _cerrarDialogoCargaAccion() {
    _accionConLoadingEnCurso = false;
    _cancelActionLoadingFailSafeTimer();
    _closeDialogIfOpen();
  }

  void _showErrorFeedback(String message) {
    if (Get.overlayContext == null) {
      debugPrint("[HomeVerticalAgentController] Error: $message");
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

  void _cerrarDialogoShowdownSiVisible() {
    if (!_dialogoShowdownVisible) return;
    debugPrint('[winner-flow] cerrando dialogo showdown por cambio de estado');
    _closeDialogIfOpen();
    if (Get.isDialogOpen == true) {
      Future.delayed(const Duration(milliseconds: 80), _closeDialogIfOpen);
    }
    _dialogoShowdownVisible = false;
  }

  String? _lastEstadoPartida;
  @override
  void onInit() async {
    print("se ejecuta onInit home vertical controller");
    super.onInit();
    String? storedJugadorId = await _storage.read(key: "jugador_id");
    if (storedJugadorId == null || storedJugadorId.isEmpty) {
      final storedJugadorData = await _storage.read(key: "jugador_data");
      if (storedJugadorData != null && storedJugadorData.isNotEmpty) {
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
    final storedMesa = await _storage.read(key: "codigoMesa");
    print("storedMesa: ${storedMesa}");
    _localPlayerId = int.tryParse(storedJugadorId ?? "");
    if ((_localPlayerId ?? 0) <= 0) {
      _localPlayerId = null;
    }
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
        modo_juego: "semi_automatica",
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
        jugadores_espera: const <agent.Jugador>[],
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
        fase_siguiente_partida: agent.FaseSiguientePartida(
          activa: false,
          modo_juego: "semi_automatica",
          deadline_at: "",
          segundos_restantes: 0,
          jugadores_listos: 0,
          jugadores_totales: 0,
          jugadores_minimos: 2,
        ),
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
    final bool mesaEnEspera = estadoPartida == "en_espera";
    agentState.en_espera.value = mesaEnEspera;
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

    final jugadoresSnapshot = <agent.Jugador>[
      ...response.partida.jugadores,
      ...response.partida.jugadores_espera,
    ];

    final Map<int, String> estados = {};
    final jugadoresLegacy = jugadoresSnapshot.map((jugador) {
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
    if (localPlayer.id > 0) {
      _localPlayerId = localPlayer.id;
    }

    agentState.modo_juego_actual.value =
        response.mesa.modo_juego.toLowerCase().trim();
    _syncReadyPhase(response, jugadoresSnapshot);

    _assignPlayersToState(jugadoresLegacy, localPlayer, estados);

    final estadoJugadorLocal = (estados[_localPlayerId] ?? "").toLowerCase();
    final bool localEnSalaEspera = estadoJugadorLocal == "sala_espera";
    agentState.en_espera.value = mesaEnEspera || localEnSalaEspera;
    if (localEnSalaEspera) {
      accionesPermitidas = <String>{};
    }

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
    final currentBoardStage = _resolveCommunityStage(response);

    if (_isRegressiveStaleSnapshot(response)) {
      return;
    }

    if (_accionConLoadingEnCurso) {
      debugPrint(
          '[action-flow] closing loading dialog after realtime state update');
      _cerrarDialogoCargaAccion();
    }

    agentResponse = response;
    _hydrateFromAgentResponse(response);

    await _syncCommunityCardsFromServer(
      response.partida.cartasComunitarias,
      currentBoardStage,
    );

    final currentEstado = response.partida.estado_partida.toLowerCase();
    final ganadores = _normalizarGanadoresShowdown(
      response.partida.ganadores,
      response.partida.pozos,
    );
    if (ganadores.length != response.partida.ganadores.length) {
      debugPrint(
        '[winner-flow] ganadores normalizados raw=${response.partida.ganadores.length} final=${ganadores.length}',
      );
    }
    final enShowdown =
        currentEstado == "esperando_ganador" || currentEstado == "finalizada";

    if (enShowdown && ganadores.isNotEmpty) {
      _ultimosGanadoresMostrables = List<agent.Ganador>.from(ganadores);
      _ultimosPozosGanadores = List<agent.Pozo>.from(response.partida.pozos);
      final ganadoresActualesKeys = ganadores.map(_buildGanadorKey).toSet();
      final ganadoresNuevos = ganadores
          .where(
            (ganador) =>
                !_ganadoresProcesados.contains(_buildGanadorKey(ganador)),
          )
          .toList();
      debugPrint(
        '[winner-flow] estado=$currentEstado total=${ganadores.length} nuevos=${ganadoresNuevos.length}',
      );

      if (currentEstado == "esperando_ganador" && ganadoresNuevos.isNotEmpty) {
        _mostrarMensajesGanadoresPorBote(
          ganadoresNuevos,
          agentState.jugadores,
          response.partida.pozos,
        );
      }

      if (currentEstado == "finalizada" &&
          (previousEstado != "finalizada" || ganadoresNuevos.isNotEmpty)) {
        final bool esperarPopupLegacy =
            !agentState.espera_siguiente_partida.value;
        _mostrarGanadores(
          ganadores,
          agentState.jugadores,
          pozos: response.partida.pozos,
          mostrarEsperaNuevaPartidaAlAceptar: esperarPopupLegacy,
        );
      }

      _ganadoresProcesados = ganadoresActualesKeys;
    } else if (!enShowdown) {
      _ganadoresProcesados.clear();
      _ultimosGanadoresMostrables = <agent.Ganador>[];
      _ultimosPozosGanadores = <agent.Pozo>[];
      _cerrarDialogoShowdownSiVisible();
    }

    if (previousEstado == "finalizada" &&
        currentEstado == "activa" &&
        !agentState.en_espera.value) {
      startNewRoundCountdown();
    } else if (currentEstado != "activa") {
      agentState.nueva_ronda_iniciando.value = false;
    }
    _lastEstadoPartida = currentEstado;

    _syncTurnTimerState();

    distribuirSaldoaFichas();
    recalcularSaldo();
    determinarTotales();
    update(["juego", "mesaGeneral", "mesaVerde", "apuesta", "fichas", "pots"]);
  }

  bool _isRegressiveStaleSnapshot(agent.AgentResponse incoming) {
    final previous = agentResponse;
    final previousPartidaId = previous.partida.id;
    final incomingPartidaId = incoming.partida.id;
    if (previousPartidaId <= 0 ||
        incomingPartidaId <= 0 ||
        previousPartidaId != incomingPartidaId) {
      return false;
    }

    final previousEstado = previous.partida.estado_partida.toLowerCase();
    final incomingEstado = incoming.partida.estado_partida.toLowerCase();
    final previousEnShowdown =
        previousEstado == "esperando_ganador" || previousEstado == "finalizada";
    final incomingEnShowdown =
        incomingEstado == "esperando_ganador" || incomingEstado == "finalizada";

    if (previousEnShowdown && !incomingEnShowdown) {
      debugPrint(
        "[winner-flow] stale snapshot ignored: partida=$incomingPartidaId estado_regresivo $previousEstado -> $incomingEstado",
      );
      return true;
    }

    final incomingModo = incoming.mesa.modo_juego.toLowerCase().trim();
    final previousReady = previous.partida.fase_siguiente_partida.activa;
    final incomingReady = incoming.partida.fase_siguiente_partida.activa;
    if (incomingModo == "automatica" &&
        previousEstado == "finalizada" &&
        incomingEstado == "finalizada" &&
        previousReady &&
        !incomingReady) {
      debugPrint(
        "[winner-flow] stale snapshot ignored: partida=$incomingPartidaId removed ready phase unexpectedly",
      );
      return true;
    }

    return false;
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
    List<agent.Ganador> ganadores,
    List<Jugador> jugadores, {
    List<agent.Pozo> pozos = const <agent.Pozo>[],
    bool mostrarEsperaNuevaPartidaAlAceptar = false,
  }) {
    if (ganadores.isEmpty) return;
    _dialogoShowdownVisible = true;
    final jugadoresPorId = {
      for (final jugador in jugadores) jugador.id: jugador,
    };
    final pozosPorId = {
      for (final pozo in pozos) pozo.pot_id: pozo,
    };
    final ganadoresPorPozo = <int, int>{};
    for (final ganador in ganadores) {
      ganadoresPorPozo[ganador.pot_id] =
          (ganadoresPorPozo[ganador.pot_id] ?? 0) + 1;
    }
    final tiles = ganadores
        .map((ganador) => _ganadorTile(
              ganador,
              jugadoresPorId,
              pozosPorId,
              ganadoresPorPozo,
              ganadores.length,
            ))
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
              GetBuilder<HomeVerticalAgentController>(
                id: "juego",
                builder: (_) => _buildReadySectionInsideWinnersDialog(),
              ),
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
                  onPressed: () {
                    _closeDialogIfOpen();
                    _dialogoShowdownVisible = false;
                    if (mostrarEsperaNuevaPartidaAlAceptar) {
                      Future.delayed(
                        const Duration(milliseconds: 120),
                        _mostrarDialogoEsperaNuevaPartida,
                      );
                    }
                  },
                  child: const Text('Aceptar'),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
    );
  }

  Widget _buildReadySectionInsideWinnersDialog() {
    final modo = agentState.modo_juego_actual.value;
    final mostrar =
        modo == "automatica" && agentState.espera_siguiente_partida.value;
    if (!mostrar) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xffF6B630), width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Listo para la siguiente ronda?",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${agentState.ready_jugadores_listos.value}/${agentState.ready_jugadores_totales.value} jugadores listos",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xffF6B630),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Inicio automatico en ${agentState.ready_segundos_restantes.value}s",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff4dd61d),
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.white24,
                disabledForegroundColor: Colors.white70,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onPressed: agentState.ready_local_confirmado.value
                  ? null
                  : confirmarListoSiguientePartida,
              child: Text(
                agentState.ready_local_confirmado.value
                    ? "Listo confirmado"
                    : "Confirmar listo",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ganadorTile(
    agent.Ganador ganador,
    Map<int, Jugador> jugadoresPorId,
    Map<int, agent.Pozo> pozosPorId,
    Map<int, int> ganadoresPorPozo,
    int totalGanadores,
  ) {
    final jugador = jugadoresPorId[ganador.user_id];
    final esLocal = ganador.user_id == _localPlayerId;
    final cartas = ganador.cartas_finales.map(_formatCarta).toList();
    final cartasTexto =
        cartas.isEmpty ? 'Sin cartas registradas' : cartas.join(' • ');
    final montoVisible = _resolverMontoGanadoVisible(
      ganador,
      pozosPorId,
      ganadoresPorPozo,
      totalGanadores,
    );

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
            'Monto ganado: \$$montoVisible',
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

  int _resolverMontoGanadoVisible(
    agent.Ganador ganador,
    Map<int, agent.Pozo> pozosPorId,
    Map<int, int> ganadoresPorPozo,
    int totalGanadores,
  ) {
    final montoGanado = ganador.monto_ganado;
    if (montoGanado > 0) return montoGanado;

    final montoPozo = pozosPorId[ganador.pot_id]?.monto ?? 0;
    if (montoPozo > 0) {
      final ganadoresEnPozo = ganadoresPorPozo[ganador.pot_id] ?? 1;
      if (ganadoresEnPozo > 1) {
        return (montoPozo / ganadoresEnPozo).floor();
      }
      return montoPozo;
    }

    if (totalGanadores == 1 && agentResponse.mesa.boteTotal > 0) {
      return agentResponse.mesa.boteTotal;
    }
    return 0;
  }

  void _mostrarDialogoEsperaNuevaPartida() {
    _dialogoShowdownVisible = true;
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
              Image.asset('assets/images/logo_blanco.png', width: 150),
              const SizedBox(height: 14),
              const Text(
                'Esperando el comienzo\nde una partida nueva',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff4dd61d),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _mostrarDialogoComprarTimeBank,
                  child: const Text('Comprar Time Bank'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xffF6B630),
                    side: const BorderSide(color: Color(0xffF6B630), width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {
                    if (_ultimosGanadoresMostrables.isEmpty) {
                      _showErrorFeedback(
                        "Aún no hay ganadores disponibles para mostrar",
                      );
                      return;
                    }
                    _closeDialogIfOpen();
                    _dialogoShowdownVisible = false;
                    _mostrarGanadores(
                      _ultimosGanadoresMostrables,
                      agentState.jugadores,
                      pozos: _ultimosPozosGanadores,
                      mostrarEsperaNuevaPartidaAlAceptar: true,
                    );
                  },
                  child: const Text('Ver ganador'),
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

  void _mostrarDialogoComprarTimeBank() {
    _dialogoShowdownVisible = true;
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1B1B1B),
        title: const Text(
          "Comprar Time Bank",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "Selecciona cuántos time banks deseas comprar para la siguiente partida (máx. 3 por compra).",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _closeDialogIfOpen();
              _dialogoShowdownVisible = false;
              _comprarTimeBanksParaProximaPartida(1);
            },
            child: const Text("+1"),
          ),
          TextButton(
            onPressed: () {
              _closeDialogIfOpen();
              _dialogoShowdownVisible = false;
              _comprarTimeBanksParaProximaPartida(2);
            },
            child: const Text("+2"),
          ),
          TextButton(
            onPressed: () {
              _closeDialogIfOpen();
              _dialogoShowdownVisible = false;
              _comprarTimeBanksParaProximaPartida(3);
            },
            child: const Text("+3"),
          ),
        ],
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.75),
    );
  }

  Future<void> _comprarTimeBanksParaProximaPartida(int cantidad) async {
    if (cantidad <= 0) return;

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: Center(
          child: Column(
            children: [
              Image.asset('assets/images/logo_blanco.png', width: 240),
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                "Comprando $cantidad time bank...",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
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

    final request = await _ejecutarAccionUnificada(
      accion: "comprar_timebank",
      monto: cantidad.toString(),
    );
    debugPrint(
      '[timebank-buy] cantidad=$cantidad status=${request.status} code=${request.code} message=${request.message}',
    );
    _closeDialogIfOpen();

    if (request.status == "success") {
      await getInfoMesa();
      Get.snackbar(
        "Time Bank",
        request.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xff4dd61d),
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        "Time Bank",
        request.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String _formatCarta(agent.Carta carta) =>
      '${carta.valor.toUpperCase()} de ${carta.palo}';

  List<agent.Ganador> _normalizarGanadoresShowdown(
    List<agent.Ganador> ganadores,
    List<agent.Pozo> pozos,
  ) {
    if (ganadores.isEmpty) {
      return <agent.Ganador>[];
    }

    final porPotUsuario = <String, agent.Ganador>{};
    for (final ganador in ganadores) {
      final key = '${ganador.pot_id}-${ganador.user_id}';
      final actual = porPotUsuario[key];
      if (actual == null || _esGanadorMejor(ganador, actual)) {
        porPotUsuario[key] = ganador;
      }
    }

    final dedupe = porPotUsuario.values.toList();
    final porPozo = <int, List<agent.Ganador>>{};
    for (final ganador in dedupe) {
      porPozo.putIfAbsent(ganador.pot_id, () => <agent.Ganador>[]).add(ganador);
    }

    final montoPozoPorId = {for (final pozo in pozos) pozo.pot_id: pozo.monto};
    final normalizados = <agent.Ganador>[];

    porPozo.forEach((potId, lista) {
      final hayMontosPositivos =
          lista.any((ganador) => ganador.monto_ganado > 0);
      if (hayMontosPositivos) {
        normalizados.addAll(
          lista.where((ganador) => ganador.monto_ganado > 0),
        );
        return;
      }

      final montoPozo = montoPozoPorId[potId] ?? 0;
      if (montoPozo > 0 && lista.length > 1) {
        // If all rows are zero for the same pot, keep all candidates (tie/manual split fallback).
        normalizados.addAll(lista);
        return;
      }

      normalizados.addAll(lista);
    });

    normalizados.sort((a, b) {
      final byPot = a.pot_id.compareTo(b.pot_id);
      if (byPot != 0) return byPot;
      final byMonto = b.monto_ganado.compareTo(a.monto_ganado);
      if (byMonto != 0) return byMonto;
      return a.user_id.compareTo(b.user_id);
    });

    return normalizados;
  }

  bool _esGanadorMejor(agent.Ganador candidato, agent.Ganador actual) {
    int score(agent.Ganador ganador) {
      final jugada = ganador.jugada.toLowerCase().trim();
      final bonusJugada =
          (jugada.isNotEmpty && jugada != 'asignado_manual') ? 1000 : 0;
      return (ganador.monto_ganado * 10000) +
          (ganador.cartas_finales.length * 100) +
          bonusJugada;
    }

    return score(candidato) > score(actual);
  }

  String _buildGanadorKey(agent.Ganador ganador) {
    final cartasKey = ganador.cartas_finales
        .map((carta) =>
            '${carta.valor.toUpperCase()}-${carta.palo.toLowerCase()}')
        .join('|');
    final jugada = ganador.jugada.toLowerCase().trim();
    return '${ganador.pot_id}-${ganador.user_id}-${ganador.monto_ganado}-$jugada-$cartasKey';
  }

  void _mostrarMensajesGanadoresPorBote(
    List<agent.Ganador> ganadores,
    List<Jugador> jugadores,
    List<agent.Pozo> pozos,
  ) {
    if (ganadores.isEmpty) return;

    final jugadoresPorId = {
      for (final jugador in jugadores) jugador.id: jugador,
    };
    final indicesPot = <int, int>{};
    for (int i = 0; i < pozos.length; i++) {
      final potId = pozos[i].pot_id;
      indicesPot.putIfAbsent(potId, () => i);
    }

    final mensajes = ganadores.map((ganador) {
      final jugador = jugadoresPorId[ganador.user_id];
      final nombreJugador = jugador?.name ?? 'player ${ganador.user_id}';
      final potVisible = indicesPot[ganador.pot_id] ?? ganador.pot_id;
      final jugada = _buildDescripcionJugada(ganador);
      return 'El ganador del bote $potVisible es $nombreJugador, con $jugada';
    }).toList();
    debugPrint('[winner-flow] mensajes=${mensajes.join(' | ')}');

    Get.snackbar(
      'Ganador detectado',
      mensajes.join('\n'),
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 6),
      backgroundColor: const Color(0xFF1B1B1B),
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }

  String _buildDescripcionJugada(agent.Ganador ganador) {
    final jugada = _normalizarNombreJugada(ganador.jugada);
    final valorPar = _detectarValorPar(ganador.cartas_finales);

    if ((jugada.isEmpty || jugada == 'Par') && valorPar != null) {
      return 'un Par $valorPar-$valorPar';
    }

    if (jugada.isNotEmpty) {
      final usaUna = jugada == 'Escalera' ||
          jugada == 'Escalera de color' ||
          jugada == 'Escalera real' ||
          jugada == 'Carta alta';
      final articulo = usaUna ? 'una' : 'un';
      return '$articulo $jugada';
    }

    if (ganador.cartas_finales.isNotEmpty) {
      final cartas = ganador.cartas_finales
          .take(2)
          .map((carta) => carta.valor.toUpperCase())
          .join('-');
      return 'la mano $cartas';
    }

    return 'una jugada manual';
  }

  String _normalizarNombreJugada(String rawJugada) {
    final jugada = rawJugada.toLowerCase().replaceAll('_', ' ').trim();
    switch (jugada) {
      case '':
      case '0':
      case 'asignado manual':
      case 'asignado_manual':
        return '';
      case 'pair':
      case 'one pair':
      case 'onepair':
      case 'par':
        return 'Par';
      case 'two pair':
      case 'doble par':
        return 'Doble Par';
      case 'three of a kind':
      case 'trio':
      case 'trío':
      case 'set':
        return 'Trio';
      case 'straight':
      case 'escalera':
        return 'Escalera';
      case 'flush':
      case 'color':
        return 'Color';
      case 'full house':
      case 'full':
        return 'Full House';
      case 'four of a kind':
      case 'poker':
        return 'Poker';
      case 'straight flush':
      case 'escalera de color':
        return 'Escalera de color';
      case 'royal flush':
      case 'escalera real':
        return 'Escalera real';
      case 'high card':
      case 'carta alta':
        return 'Carta alta';
      default:
        if (jugada.isEmpty) return '';
        return jugada[0].toUpperCase() + jugada.substring(1);
    }
  }

  String? _detectarValorPar(List<agent.Carta> cartas) {
    final conteo = <String, int>{};
    for (final carta in cartas) {
      final valor = carta.valor.toUpperCase().trim();
      if (valor.isEmpty) continue;
      conteo[valor] = (conteo[valor] ?? 0) + 1;
    }

    for (final entry in conteo.entries) {
      if (entry.value >= 2) {
        return entry.key;
      }
    }
    return null;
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
    print(
        '[handleUsuarioLogueado] jugadoresData.length=${jugadoresData.length}');
    final jugadores = jugadoresData
        .map((data) => _mapLoggedPlayer(data))
        .whereType<Jugador>()
        .toList();
    print(
        '[handleUsuarioLogueado] parsed jugadores: count=${jugadores.length} ids=${jugadores.map((j) => j.id).toList()}');

    final estados = <int, String>{};
    for (final raw in jugadoresData) {
      if (raw is Map<String, dynamic>) {
        final id = _safeInt(raw['id']);
        estados[id] = _safeString(raw['estado_jugador']).toLowerCase();
      }
    }
    print('[handleUsuarioLogueado] estados=$estados');

    if (jugadores.isEmpty) {
      final estadoActual = agentResponse.partida.estado_partida.toLowerCase();
      final bool tieneContextoActivo = agentState.jugadores.isNotEmpty ||
          estadoActual == "activa" ||
          estadoActual == "en_curso" ||
          estadoActual == "en_juego" ||
          estadoActual == "esperando_ganador" ||
          estadoActual == "esperando_dealer";
      if (tieneContextoActivo) {
        print(
            '[handleUsuarioLogueado] empty jugadores payload ignored to avoid wiping active state');
        return;
      }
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
      agentState.espera_siguiente_partida.value = false;
      agentState.ready_local_confirmado.value = false;
      agentState.ready_segundos_restantes.value = 0;
      agentState.ready_jugadores_listos.value = 0;
      agentState.ready_jugadores_totales.value = 0;
      agentState.ready_jugadores_minimos.value = 0;
      _stopReadyPhaseTimer();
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
    print(
        '[handleUsuarioLogueado] localPlayer.id=${localPlayer.id} seat=${localPlayer.detalle?.first.posicionJugadorEnSilla} saldo=${localPlayer.saldo}');
    _localPlayerId = localPlayer.id;

    _assignPlayersToState(jugadores, localPlayer, estados);
    print(
        '[handleUsuarioLogueado] assigned jugadorLocal id=${agentState.jugadorLocal?.value.id} seat=${agentState.jugadorLocal?.value.detalle?.first.posicionJugadorEnSilla}');

    final local = agentState.jugadorLocal?.value;
    totalFichas = local != null ? int.tryParse(local.saldo) ?? 0 : 0;
    accionesPermitidas = <String>{};
    print(
        '[handleUsuarioLogueado] totalFichas=$totalFichas accionesPermitidas=$accionesPermitidas');

    agentState.en_espera.value = true;
    agentState.datosOk.value =
        (local?.detalle?.first.cartas?.isNotEmpty ?? false);
    agentState.esperando_dealer.value = false;
    agentState.jugador_retirado.value =
        (estados[local?.id ?? _localPlayerId ?? 0] ?? "") == "retirado";
    agentState.nueva_ronda_iniciando.value = false;
    agentState.espera_siguiente_partida.value = false;
    agentState.ready_local_confirmado.value = false;
    agentState.ready_segundos_restantes.value = 0;
    agentState.ready_jugadores_listos.value = 0;
    agentState.ready_jugadores_totales.value = 0;
    agentState.ready_jugadores_minimos.value = 0;
    _stopReadyPhaseTimer();
    print(
        '[handleUsuarioLogueado] flags -> en_espera=${agentState.en_espera.value} datosOk=${agentState.datosOk.value} esperando_dealer=${agentState.esperando_dealer.value} retirado=${agentState.jugador_retirado.value} nueva_ronda=${agentState.nueva_ronda_iniciando.value}');

    final mesaActual = agentResponse.mesa;
    final mesaId = _safeInt(payload['mesa_id'], mesaActual.id);
    final estadoMesa = payload['estado_mesa']?.toString() ?? mesaActual.estado;
    print(
        '[handleUsuarioLogueado] mesaId=$mesaId estadoMesa=$estadoMesa mesaActual.id=${mesaActual.id}');

    final agentPlayers =
        jugadoresData.map((data) => _mapLoggedPlayerAgent(data)).toList();
    print('[handleUsuarioLogueado] agentPlayers count=${agentPlayers.length}');

    agentResponse = agent.AgentResponse(
      mesa: agent.Mesa(
        id: mesaId,
        mesa_id: mesaActual.mesa_id,
        estado: estadoMesa,
        modalidad: mesaActual.modalidad,
        modo_juego: mesaActual.modo_juego,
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
        jugadores_espera: const <agent.Jugador>[],
        cartasComunitarias: agentResponse.partida.cartasComunitarias,
        pozos: const <agent.Pozo>[],
        ganadores: const <agent.Ganador>[],
        turno_actual: agent.TurnoActual(
          jugador_id: null,
          fase: "preflop",
          acciones_permitidas: const <String>[],
        ),
        estado: "esperando_jugadores",
        fase_siguiente_partida: agent.FaseSiguientePartida(
          activa: false,
          modo_juego: mesaActual.modo_juego,
          deadline_at: "",
          segundos_restantes: 0,
          jugadores_listos: 0,
          jugadores_totales: 0,
          jugadores_minimos: 2,
        ),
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
        listo_siguiente_partida: false,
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
      listo_siguiente_partida: false,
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

  void _syncTurnTimerState() {
    final shouldPause = agentState.en_espera.isTrue ||
        agentState.esperando_dealer.isTrue ||
        agentState.ronda_finalizada.isTrue ||
        agentState.espera_siguiente_partida.isTrue ||
        agentState.nueva_ronda_iniciando.isTrue;
    if (shouldPause) {
      pauseTimer();
      return;
    }

    if (agentState.jugadorLocal?.value.detalle?.first.es_turno == "1") {
      startTimer();
    } else {
      pauseTimer();
    }
  }

  void _stopReadyPhaseTimer() {
    _readyPhaseTimer?.cancel();
    _readyPhaseTimer = null;
  }

  void _startReadyPhaseTimerIfNeeded() {
    if (_readyPhaseTimer != null && _readyPhaseTimer!.isActive) {
      return;
    }
    _readyPhaseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!agentState.espera_siguiente_partida.value) {
        timer.cancel();
        _readyPhaseTimer = null;
        return;
      }

      final remaining = agentState.ready_segundos_restantes.value;
      if (remaining > 0) {
        agentState.ready_segundos_restantes.value = remaining - 1;
      } else {
        unawaited(_resolverSiguientePartidaSiCorresponde());
      }
      update(["juego"]);
    });
  }

  void _syncReadyPhase(
      agent.AgentResponse response, List<agent.Jugador> jugadoresSnapshot) {
    final fase = response.partida.fase_siguiente_partida;
    final modoJuego = response.mesa.modo_juego.toLowerCase().trim();
    final bool activa = modoJuego == "automatica" && fase.activa;

    agentState.modo_juego_actual.value = modoJuego;
    agentState.espera_siguiente_partida.value = activa;
    agentState.ready_jugadores_listos.value = fase.jugadores_listos;
    agentState.ready_jugadores_totales.value = fase.jugadores_totales;
    agentState.ready_jugadores_minimos.value = fase.jugadores_minimos;
    agentState.ready_segundos_restantes.value =
        fase.segundos_restantes < 0 ? 0 : fase.segundos_restantes;

    bool localListo = false;
    final localPlayerId = _localPlayerId ?? 0;
    if (localPlayerId > 0) {
      for (final jugador in jugadoresSnapshot) {
        if (jugador.id == localPlayerId) {
          localListo = jugador.listo_siguiente_partida;
          break;
        }
      }
    }
    agentState.ready_local_confirmado.value = localListo;

    if (activa) {
      _startReadyPhaseTimerIfNeeded();
    } else {
      _stopReadyPhaseTimer();
      _readyPhaseResolveInFlight = false;
      _readyPhaseReadyInFlight = false;
      _lastReadyResolveAt = null;
      agentState.ready_segundos_restantes.value = 0;
      agentState.ready_local_confirmado.value = false;
      agentState.ready_jugadores_listos.value = 0;
      agentState.ready_jugadores_totales.value = 0;
      agentState.ready_jugadores_minimos.value = 0;
    }
  }

  Future<void> confirmarListoSiguientePartida() async {
    if (!agentState.espera_siguiente_partida.value ||
        agentState.ready_local_confirmado.value ||
        _readyPhaseReadyInFlight) {
      return;
    }

    _readyPhaseReadyInFlight = true;
    try {
      final request = await _ejecutarAccionUnificada(
        accion: "listo_siguiente_partida",
        monto: "0",
      );
      if (request.status == "success") {
        agentState.ready_local_confirmado.value = true;
      } else {
        _showErrorFeedback(request.message);
      }
    } catch (error) {
      _showErrorFeedback("No se pudo confirmar que estás listo.");
    } finally {
      _readyPhaseReadyInFlight = false;
      update(["juego"]);
    }
  }

  Future<void> _resolverSiguientePartidaSiCorresponde() async {
    if (!agentState.espera_siguiente_partida.value ||
        _readyPhaseResolveInFlight) {
      return;
    }
    final now = DateTime.now();
    if (_lastReadyResolveAt != null &&
        now.difference(_lastReadyResolveAt!).inSeconds < 3) {
      return;
    }
    _lastReadyResolveAt = now;

    _readyPhaseResolveInFlight = true;
    try {
      await _ejecutarAccionUnificada(
        accion: "resolver_siguiente_partida",
        monto: "0",
      );
    } catch (_) {
      // Match updates will continue via pusher; keep silent retry behavior.
    } finally {
      _readyPhaseResolveInFlight = false;
    }
  }

  // Countdown timer for new round starting
  void startNewRoundCountdown() {
    agentState.nueva_ronda_iniciando.value = true;
    agentState.countdown_ronda.value = 5;
    _syncTurnTimerState();

    Timer.periodic(Duration(seconds: 1), (timer) {
      if (agentState.countdown_ronda.value > 1) {
        agentState.countdown_ronda.value--;
      } else {
        timer.cancel();
        agentState.nueva_ronda_iniciando.value = false;
        agentState.countdown_ronda.value = 5; // Reset for next time
        _syncTurnTimerState();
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
        _closeDialogIfOpen();
        update(["juego"]);
      } else {
        _closeDialogIfOpen();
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
    _stopReadyPhaseTimer();
    _cancelActionLoadingFailSafeTimer();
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
    if (_accionConLoadingEnCurso) {
      debugPrint(
          "[action-flow] action ignored while another action is in progress");
      return;
    }
    _mostrarDialogoCargaAccion();

    try {
      // Execute the function passed to this method
      Requestapuesta response = await funcion();

      // Check for success or error response
      if (response.code != 200) {
        print("Code: ${response.code}");
        print("Error: ${response.message}");
        // If an error occurs, close the dialog and show the snackbar
        _cerrarDialogoCargaAccion();
        _showErrorFeedback(response.message);
      } else {
        limpiarFichaLista();
        determinarTotales();
        await getInfoMesa();
        _cerrarDialogoCargaAccion();
        if (Get.overlayContext != null &&
            response.message.isNotEmpty &&
            response.message.toLowerCase() != "ok") {
          Get.snackbar(
            "Acción enviada",
            response.message,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.shade700,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      // Handle unexpected errors
      _cerrarDialogoCargaAccion();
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
      case "h":
        return "♥";
      case "diamante":
      case "diamantes":
      case "diamond":
      case "diamonds":
      case "d":
        return "♦";
      case "pica":
      case "picas":
      case "espada":
      case "espadas":
      case "spade":
      case "spades":
      case "s":
        return "♠";
      case "trebol":
      case "trebols":
      case "treboles":
      case "clubes":
      case "club":
      case "clubs":
      case "c":
        return "♣";
      default:
        return "";
    }
  }

  Future<Requestapuesta> _ejecutarAccionUnificada({
    required String accion,
    required String monto,
  }) async {
    final partidaActual = partida;
    final bool placeholderPartida = partidaActual != null &&
        partidaActual.id == 1 &&
        agentState.jugadores.isEmpty;
    if (partidaActual == null || partidaActual.id <= 0 || placeholderPartida) {
      print("accion blocked: partida not hydrated");
      Get.snackbar(
        "Sincronización",
        "Esperando sincronización de partida",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return Requestapuesta(
        status: "error",
        code: 409,
        message: "Esperando sincronización de partida",
      );
    }

    final String? storedJugadorId = await _storage.read(key: "jugador_id");
    final int? resolvedJugadorId = int.tryParse((storedJugadorId ?? "").trim());
    if (resolvedJugadorId == null || resolvedJugadorId <= 0) {
      print("accion blocked: jugador_id not hydrated");
      Get.snackbar(
        "Sincronización",
        "Esperando sincronización de partida",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return Requestapuesta(
        status: "error",
        code: 409,
        message: "Esperando sincronización de partida",
      );
    }

    return repository.accion(
      mesa_id: partidaActual.mesaId.toString(),
      partida_id: partidaActual.id.toString(),
      jugador_id: resolvedJugadorId.toString(),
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
            (num.tryParse(
                    agentState.jugadorLocal!.value.detalle!.first.apuesta) ??
                0))
        .toString();
    print(agentState.jugadorLocal!.value.detalle!.first.apuesta);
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

class AgentGameState {
  final en_espera = false.obs;
  final ronda_finalizada = false.obs;
  final datosOk = false.obs;
  final esperando_dealer = false.obs;
  final jugador_retirado = false.obs;
  final nueva_ronda_iniciando = false.obs;
  final countdown_ronda = 5.obs;
  final espera_siguiente_partida = false.obs;
  final ready_segundos_restantes = 0.obs;
  final ready_jugadores_listos = 0.obs;
  final ready_jugadores_totales = 0.obs;
  final ready_jugadores_minimos = 0.obs;
  final ready_local_confirmado = false.obs;
  final modo_juego_actual = "semi_automatica".obs;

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
    espera_siguiente_partida.value = false;
    ready_segundos_restantes.value = 0;
    ready_jugadores_listos.value = 0;
    ready_jugadores_totales.value = 0;
    ready_jugadores_minimos.value = 0;
    ready_local_confirmado.value = false;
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
