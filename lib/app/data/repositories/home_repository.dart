import 'package:com.dima.digixpoker/app/data/models/RequestApuesta.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestGenerico.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestIgualarApuesta.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestLogin.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestLogout.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestSala.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestSalas.dart';
import 'package:com.dima.digixpoker/app/data/models/RequestVincularDispositivo.dart';
import 'package:dio/src/response.dart';
import 'package:get/get.dart' hide Response;

import '../models/RequestCartas.dart';
import '../models/RequestInfoMesa.dart';
import '../providers/home_api.dart';

class HomeRepository {
  final HomeAPI _api = Get.find<HomeAPI>();

  Future<RequestLogin> iniciarSesion(String userName, String password) =>
      _api.iniciarSesion(userName, password);
  Future<RequestVincularDispositivo?> vincularDispositivo(String codigo) =>
      _api.vincularDispositivo(codigo);
  Future<RequestInfoMesa?> getInfoMesa() => _api.getInfoMesa();
  Future<Requestapuesta> apostar(String valorFicha, String partida_id,
          String ronda_id, String accion_jugador) =>
      _api.apostar(valorFicha, partida_id, ronda_id, accion_jugador);
  Future<Requestapuesta> accion({
    required String mesa_id,
    required String partida_id,
    String? jugador_id,
    required String accion,
    String? monto,
    Map<String, dynamic>? metadata,
  }) =>
      _api.accion(
        mesa_id: mesa_id,
        partida_id: partida_id,
        jugador_id: jugador_id,
        accion: accion,
        monto: monto,
        metadata: metadata,
      );
  Future<Requestlogout> logout() => _api.logout();
  Future<RequestGenerico> usarTimeBank(String partida_id) =>
      _api.usarTimeBank(partida_id);
  Future<RequestGenerico> verificarVinculacion() => _api.verificarVinculacion();
  Future<RequestGenerico> emitirEventoMesaAgente(String codigoMesa) =>
      _api.emitirEventoMesaAgente(codigoMesa);
  Future<bool> verificarToken() => _api.verificarToken();
}
