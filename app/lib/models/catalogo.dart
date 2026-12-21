import 'farmaco.dart';

/// Il catalogo AIFA scaricato: i metadati del file e l'elenco dei farmaci.
class Catalogo {
  final String aggiornato; // data dei dati AIFA, es. "2026-12-04"
  final String fonte;
  final String licenza;
  final List<Farmaco> farmaci;

  const Catalogo({
    required this.aggiornato,
    required this.fonte,
    required this.licenza,
    required this.farmaci,
  });

  /// Da JSON (il contenuto di farmaci.json) a oggetto.
  factory Catalogo.fromJson(Map<String, dynamic> json) => Catalogo(
        aggiornato: json['aggiornato'] as String,
        fonte: json['fonte'] as String,
        licenza: json['licenza'] as String,
        farmaci: [
          for (final f in json['farmaci'] as List)
            Farmaco.fromJson(Map<String, dynamic>.from(f as Map)),
        ],
      );

  /// Cerca per nome commerciale o principio attivo,
  /// senza distinguere maiuscole e minuscole. Servono almeno 2 lettere.
  List<Farmaco> cerca(String testo) {
    final cercato = testo.trim().toLowerCase();
    if (cercato.length < 2) return const [];
    return [
      for (final f in farmaci)
        if (f.nome.toLowerCase().contains(cercato) ||
            f.principioAttivo.toLowerCase().contains(cercato))
          f,
    ];
  }
}