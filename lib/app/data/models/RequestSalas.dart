import 'package:com.dima.digixpoker/app/data/models/Sala.dart';
import 'package:meta/meta.dart';
import 'dart:convert';

class RequestSalas {
  final List<Sala> salas;

  RequestSalas({
    required this.salas,
  });

  factory RequestSalas.fromJson(String str) => RequestSalas.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestSalas.fromMap(Map<String, dynamic> json) => RequestSalas(
    salas: List<Sala>.from(json["salas"].map((x) => Sala.fromMap(x))),
  );

  Map<String, dynamic> toMap() => {
    "salas": List<dynamic>.from(salas.map((x) => x.toMap())),
  };
}




