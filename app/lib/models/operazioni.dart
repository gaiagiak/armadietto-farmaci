import 'confezione.dart';
import 'dart:math' show min;

/// Operazioni sulle confezioni. Sono funzioni "pure": ricevono una confezione
/// e ne restituiscono una nuova, senza salvare niente.
/// Scritte e provate in DartPad (esercizi del 18 dicembre).

/// Apre una scatola. Già aperta: resta uguale. Quantità 1: diventa aperta.
/// Quantità > 1: una aperta (stesso id) + le restanti chiuse (id nuovo,
/// perché in Hive l'id è la chiave e due voci uguali si sovrascriverebbero).
List<Confezione> apriScatola(
  Confezione c, {
  required DateTime data,
  required int giorni,
}) {
  if (c.aperta) return [c];

  if (c.quantita == 1) {
    return [c.copyWith(dataApertura: data, giorniDopoApertura: giorni)];
  } else {
    final aperta = c.copyWith(
      dataApertura: data,
      giorniDopoApertura: giorni,
      quantita: 1,
    );
    final chiuse =
        c.copyWith(id: Confezione.nuovoId(), quantita: c.quantita - 1);
    return [aperta, chiuse];
  }
}

/// Segna l'uso di compresse o bustine.
/// Non contabile o già finita: resta uguale.
Confezione usaUnita(Confezione c, {int quante = 1}) {
  final rimaste = c.unitaRimaste; // variabile locale: type promotion
  if (rimaste == null || c.finita) return c;

  final nuove = rimaste - quante;
  if (nuove > 0) return c.copyWith(unitaRimaste: nuove);

  // La scatola in uso è finita.
  if(c.quantita > 1){
    return c.copyWith(quantita: c.quantita-1,unitaRimaste: c.unitaTotali);
  }

  return c.copyWith(unitaRimaste: 0, finita: true);
}

/// Testo da mostrare, es. "8 di 12 rimaste". Vuoto se non si conta.
String descrizioneUnita(Confezione c) {
  if (c.unitaTotali == null || c.unitaRimaste == null) return '';
  return '${c.unitaRimaste} di ${c.unitaTotali} rimaste';
}

/// Applica le modifiche fatte nel modulo, conservando il resto
/// (apertura, stato "finita", id). Non usa copyWith perché copyWith non può
/// rimettere un campo a null (es. una confezione che "non si conta più").
Confezione applicaModifiche(
  Confezione c, {
  required String nome,
  required DateTime scadenza,
  required int quantita,
  int? unitaTotali,
}) {
  // Le rimaste: se si contava già restano, ma non oltre il nuovo totale;
  // se prima non si contava, la scatola in uso è considerata piena.
  final rimaste = unitaTotali == null
      ? null
      : min(c.unitaRimaste ?? unitaTotali, unitaTotali);

  return Confezione(
    id: c.id,
    farmaco: c.farmaco,
    nomeLibero: c.farmaco == null ? nome : c.nomeLibero,
    scadenza: scadenza,
    quantita: quantita,
    dataApertura: c.dataApertura,
    giorniDopoApertura: c.giorniDopoApertura,
    finita: c.finita,
    unitaTotali: unitaTotali,
    unitaRimaste: rimaste,
  );
}