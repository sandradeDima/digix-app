import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:async';

import 'package:com.dima.digixpoker/app/data/models/AgentResponse.dart';
import 'package:com.dima.digixpoker/app/modules/home_vertical_agent/home_vertical_agent_controller.dart';
import 'package:com.dima.digixpoker/app/utils/constants.dart';
import 'package:get/get.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

class PusherControllerAgente extends GetxController {
  final PusherChannelsFlutter pusher = Get.find<PusherChannelsFlutter>();

  AgentResponse? agenteResponse;

  Mesa? mesa;
  Partida? partida;

  //Jugadores de la partida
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

  CartasComunitarias? cartasComunitarias;

  var estado_mesa = "".obs;
  var estado_partida =
      "".obs; //en_espera, finalizado, esperando_dealer, nueva_ronda
  var countdown_ronda = 5.obs;

  iniciarPusher() async {
    if (pusher.connectionState == "DISCONNECTED") {
      developer.log("-----iniciarPusher-----");
      developer.log("pusher.connectionState: ${pusher.connectionState}");
      await pusher.init(
        apiKey: PUSHER_APP_KEY,
        cluster: PUSHER_APP_CLUSTER,
        onEvent: onEvent,
        onConnectionStateChange: (state, error) {
          developer.log("pusher.connectionState: ${state}");
        },
        onError: (error, code, data) {
          developer.log("pusher.error: ${error}");
          developer.log("pusher.code: ${code}");
          developer.log("pusher.data: ${data}");
        },
      );
    }
    await pusher.connect();
    developer.log("pusher.connectionState: ${pusher.connectionState}");
  }

  conectarCanal(String nameChannel) async {
    if (pusher.connectionState == "DISCONNECTED") {
      await iniciarPusher();
    }
    developer.log("se ejecuta conectarCanal agente: $nameChannel");
    PusherChannel? canal = pusher.getChannel(nameChannel);
    // If already subscribed to this channel, resolve immediately
    if (canal != null && canal.channelName == nameChannel) {
      developer.log('ya suscrito al canal: $nameChannel');
      return;
    }

    final completer = Completer<void>();

    await pusher.subscribe(
      channelName: nameChannel,
      onSubscriptionSucceeded: (dynamic data) {
        developer.log('subscription_succeeded: $nameChannel');
        if (!completer.isCompleted) completer.complete();
      },
    );

    // Wait until subscription is confirmed (with timeout safeguard)
    await completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        throw TimeoutException('Timed out subscribing to $nameChannel');
      },
    );
  }

  void onEvent(PusherEvent event) async {
    developer.log(
        "llega evento del agente 111111111111111111111111111111111111111111");
    //event.toString());
    developer.log(event.eventName);
    developer.log("evento agenteeeeeeeeeeeeeeeeeee");
    developer.log(event.toString());

    if (event.eventName == "actualizar-juego" ||
        event.eventName == "match_updated") {
      developer.log(
          "llega evento actualizar-juego/match_updated 222222222222222222222222222222222");
      if (event.eventName == "match_updated") {
        // TODO(compat-rollout): temporary logging for unified match_updated rollout.
        developer.log("[compat-rollout][flutter][match_updated][incoming]");
      }
      try {
        final Map<String, dynamic> payload = _decodeEventData(event.data);
        if (event.eventName == "match_updated") {
          developer.log(
              "[compat-rollout][flutter][match_updated][payload] mesa_id=${payload["mesa_id"]}");
        }
        final Map<String, dynamic> response = _extractSnapshotForApply(payload);
        if (!_isValidSnapshot(response)) {
          developer.log(
              "[compat-rollout][flutter][snapshot][invalid_ignored] event=${event.eventName}");
          return;
        }
        developer.log("response: $response");
        agenteResponse = AgentResponse.fromMap(response);
        developer.log("agenteResponse: $agenteResponse");
        if (agenteResponse != null) {
          mesa = agenteResponse?.mesa;
          partida = agenteResponse?.partida;
          developer.log("mesa: $mesa");
          developer.log("partida: $partida");
          if (Get.isRegistered<HomeVerticalAgentController>()) {
            // ignore: unawaited_futures
            Get.find<HomeVerticalAgentController>()
                .applyAgentResponse(agenteResponse!);
          }
          if (event.eventName == "match_updated") {
            developer
                .log("[compat-rollout][flutter][match_updated][apply][ok]");
          }
        } else if (event.eventName == "match_updated") {
          developer.log(
              "[compat-rollout][flutter][match_updated][apply][fail] empty_response");
        }
      } catch (e) {
        if (event.eventName == "match_updated") {
          developer
              .log("[compat-rollout][flutter][match_updated][apply][fail] $e");
        }
      }
    }

    if (event.eventName == "usuario_logueado") {
      print("llega evento usuario_logueado");
      Map<String, dynamic> response = json.decode(event.data);
      print("response usuario_logueado: $response");
      if (Get.isRegistered<HomeVerticalAgentController>()) {
        Get.find<HomeVerticalAgentController>()
            .handleUsuarioLogueado(response["datos"]);
      }
    }
  }

  Map<String, dynamic> _extractSnapshotForApply(Map<String, dynamic> payload) {
    final dynamic snapshot = payload["snapshot"] ?? payload["datos"] ?? payload;
    if (snapshot is Map<String, dynamic>) {
      return snapshot;
    }
    if (snapshot is Map) {
      return Map<String, dynamic>.from(snapshot);
    }
    return payload;
  }

  bool _isValidSnapshot(Map<String, dynamic> snapshot) {
    if (snapshot.isEmpty) {
      return false;
    }
    final mesa = _asMap(snapshot["mesa"]);
    final partida = _asMap(snapshot["partida"]);
    if (mesa.isEmpty || partida.isEmpty) {
      return false;
    }
    final int mesaId = _toInt(mesa["id"]);
    final int partidaId = _toInt(partida["id"]);
    if (mesaId <= 0 || partidaId <= 0) {
      return false;
    }
    return true;
  }

  Map<String, dynamic> _decodeEventData(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    if (value is String && value.isNotEmpty) {
      try {
        final dynamic decoded = json.decode(value);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        return <String, dynamic>{};
      }
    }
    return <String, dynamic>{};
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
