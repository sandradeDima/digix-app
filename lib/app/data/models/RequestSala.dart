import 'dart:convert';

import 'package:com.dima.digixpoker/app/data/models/Sala.dart';

class RequestSala {
  final Sala sala;

  RequestSala({
    required this.sala,
  });

  factory RequestSala.fromJson(String str) => RequestSala.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory RequestSala.fromMap(Map<String, dynamic> json) => RequestSala(
    sala: Sala.fromMap(json["sala"]),
  );

  Map<String, dynamic> toMap() => {
    "sala": sala.toMap(),
  };
}