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

  /// Cerca i farmaci in cui compaiono TUTTE le parole scritte, in qualsiasi
  /// ordine, nel nome, nel principio attivo o nella descrizione della
  /// confezione (es. "tachipirina 500"). Servono almeno 2 lettere.
  List<Farmaco> cerca(String testo) {
    if (testo.trim().length < 2) return const [];
    final parole = testo
        .toLowerCase()
        .split(' ')
        .where((parola) => parola.isNotEmpty)
        .toList();

    return [
      for (final f in farmaci)
        if (parole.every((parola) =>
            '${f.nome} ${f.principioAttivo} ${f.confezione}'
                .toLowerCase()
                .contains(parola)))
          f,
    ];
  }
}

/// Prova a leggere quante unità ci sono in una scatola dalla descrizione AIFA,
/// es. "500 mg compresse, 20 compresse" → 20. Null se non le trova
/// (sciroppi, colliri, pomate...). L'utente può sempre correggere.
int? unitaDallaDescrizione(String descrizione) {
  final numeroUnita = RegExp(
    r'(\d+)\s*(compress|capsul|bustin|cpr|caps)',
    caseSensitive: false,
  );
  final trovati = numeroUnita.allMatches(descrizione);
  if (trovati.isEmpty) return null;
  return int.tryParse(trovati.last.group(1)!);
}