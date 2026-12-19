import 'farmaco.dart';

/// Una confezione che l'utente ha in casa, nel suo armadietto.
/// Diversa dal Farmaco: dello stesso farmaco puoi avere più confezioni,
/// con scadenze e aperture diverse.
class Confezione {
  final String id;                  // identificativo unico nell'armadietto
  final Farmaco? farmaco;           // dal catalogo AIFA (null se inserito a mano)
  final String? nomeLibero;         // per i prodotti non in catalogo
  final DateTime scadenza;          // data stampata sulla scatola
  final int quantita;               // quante scatole uguali
  final DateTime? dataApertura;     // null = ancora chiusa
  final int? giorniDopoApertura;    // validità dopo l'apertura, es. 28
  final bool finita;                // consumata o buttata
  final int? unitaTotali;           // compresse/bustine per scatola (null = non si contano)
  final int? unitaRimaste;          // quante ne restano nella scatola in uso

  Confezione({
    required this.id,
    this.farmaco,
    this.nomeLibero,
    required this.scadenza,
    this.quantita = 1,
    this.dataApertura,
    this.giorniDopoApertura,
    this.finita = false,
    this.unitaTotali,
    this.unitaRimaste,
  }) : assert(farmaco != null || nomeLibero != null,
            'Serve un farmaco del catalogo oppure un nome libero');

  /// Crea un id sempre diverso, basato sull'istante di creazione.
  static String nuovoId() => 'c_${DateTime.now().microsecondsSinceEpoch}';

  /// Il nome da mostrare: quello del catalogo, altrimenti quello libero.
  String get nome => farmaco?.nome ?? nomeLibero!;

  bool get aperta => dataApertura != null;

  /// Si contano le unità (compresse, bustine)?
  bool get contabile => unitaRimaste != null;

  /// Copia con alcuni campi cambiati: gli oggetti sono immutabili,
  /// quindi per "modificare" una confezione se ne crea una nuova.
  Confezione copyWith({
    String? id,
    DateTime? scadenza,
    int? quantita,
    DateTime? dataApertura,
    int? giorniDopoApertura,
    bool? finita,
    int? unitaTotali,
    int? unitaRimaste,
  }) =>
      Confezione(
        id: id ?? this.id,
        farmaco: farmaco,
        nomeLibero: nomeLibero,
        scadenza: scadenza ?? this.scadenza,
        quantita: quantita ?? this.quantita,
        dataApertura: dataApertura ?? this.dataApertura,
        giorniDopoApertura: giorniDopoApertura ?? this.giorniDopoApertura,
        finita: finita ?? this.finita,
        unitaTotali: unitaTotali ?? this.unitaTotali,
        unitaRimaste: unitaRimaste ?? this.unitaRimaste,
      );

  /// Da mappa JSON (letta da Hive) a oggetto.
  /// Hive restituisce le mappe come `Map<dynamic, dynamic>`:
  /// per questo la mappa del farmaco viene convertita con Map.from.
  factory Confezione.fromJson(Map<String, dynamic> json) => Confezione(
        id: json['id'] as String,
        farmaco: json['farmaco'] == null
            ? null
            : Farmaco.fromJson(
                Map<String, dynamic>.from(json['farmaco'] as Map)),
        nomeLibero: json['nomeLibero'] as String?,
        scadenza: DateTime.parse(json['scadenza'] as String),
        quantita: json['quantita'] as int? ?? 1,
        dataApertura: json['dataApertura'] == null
            ? null
            : DateTime.parse(json['dataApertura'] as String),
        giorniDopoApertura: json['giorniDopoApertura'] as int?,
        finita: json['finita'] as bool? ?? false,
        unitaTotali: json['unitaTotali'] as int?,
        unitaRimaste: json['unitaRimaste'] as int?,
      );

  /// Da oggetto a mappa JSON (per salvarlo in Hive).
  /// Le date diventano testo "AAAA-MM-GG": JSON non ha un tipo data.
  Map<String, dynamic> toJson() => {
        'id': id,
        'farmaco': farmaco?.toJson(),
        'nomeLibero': nomeLibero,
        'scadenza': _data(scadenza),
        'quantita': quantita,
        'dataApertura': dataApertura == null ? null : _data(dataApertura!),
        'giorniDopoApertura': giorniDopoApertura,
        'finita': finita,
        'unitaTotali': unitaTotali,
        'unitaRimaste': unitaRimaste,
      };

  static String _data(DateTime d) => d.toIso8601String().substring(0, 10);
}