import 'dart:convert';

class Carta {
  final String valor;
  final String palo;

  Carta({
    required this.valor,
    required this.palo,
  });

  factory Carta.fromJson(String str) => Carta.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Carta.fromMap(Map<String, dynamic> json) => Carta(
    valor: json["valor"],
    palo: json["palo"],
  );

  Map<String, dynamic> toMap() => {
    "valor": valor,
    "palo": palo,
  };
}




