/// Un farmaco del catalogo AIFA, cioè una riga di farmaci.json.
/// I nomi dei campi sono il "contratto" con lo script che genera il file.
class Farmaco {
  final String aic;                 // codice della confezione, 9 cifre
  final String nome;                // nome commerciale, es. TACHIPIRINA
  final String confezione;          // descrizione, es. 120 MG/5ML SCIROPPO…
  final String principioAttivo;
  final String azienda;
  final String forma;               // forma farmaceutica, es. Collirio, soluzione
  final bool daAprire;              // ha senso tracciarne l'apertura?
  final String foglioIllustrativo;  // link al PDF su AIFA

  const Farmaco({
    required this.aic,
    required this.nome,
    required this.confezione,
    required this.principioAttivo,
    required this.azienda,
    required this.forma,
    required this.daAprire,
    required this.foglioIllustrativo,
  });

  /// Da mappa JSON (letta dal file o da Hive) a oggetto.
  factory Farmaco.fromJson(Map<String, dynamic> json) => Farmaco(
        aic: json['aic'] as String,
        nome: json['nome'] as String,
        confezione: json['confezione'] as String,
        principioAttivo: json['principioAttivo'] as String,
        azienda: json['azienda'] as String,
        forma: json['forma'] as String,
        daAprire: json['daAprire'] as bool? ?? false,
        foglioIllustrativo: json['foglioIllustrativo'] as String,
      );

  /// Da oggetto a mappa JSON (per salvarlo dentro una confezione in Hive).
  Map<String, dynamic> toJson() => {
        'aic': aic,
        'nome': nome,
        'confezione': confezione,
        'principioAttivo': principioAttivo,
        'azienda': azienda,
        'forma': forma,
        'daAprire': daAprire,
        'foglioIllustrativo': foglioIllustrativo,
      };
}
