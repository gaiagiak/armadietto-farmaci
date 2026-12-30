import 'confezione.dart';

/// I tre stati che l'app mostra con i colori.
enum StatoScadenza { ok, inScadenza, scaduto }

/// Tiene solo il giorno, in UTC: così l'ora legale non sposta i conti
/// (in UTC ogni giorno dura esattamente 24 ore).
DateTime soloGiorno(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Data di apertura + giorni di validità. Null se la confezione è chiusa
/// o se l'utente non ha indicato i giorni.
DateTime? fineValiditaApertura(Confezione c) {
  final apertura = c.dataApertura;
  final giorni = c.giorniDopoApertura;
  if (apertura == null || giorni == null) return null;
  // Se il giorno supera la fine del mese, Dart passa da solo al mese dopo.
  return DateTime.utc(apertura.year, apertura.month, apertura.day + giorni);
}

/// La regola centrale dell'app: vale la prima tra la scadenza stampata
/// e la fine della validità dopo l'apertura.
DateTime scadenzaEffettiva(Confezione c) {
  final stampata = soloGiorno(c.scadenza);
  final fine = fineValiditaApertura(c);
  if (fine == null) return stampata;
  return fine.isBefore(stampata) ? fine : stampata;
}

/// Giorni tra oggi e la scadenza effettiva (negativo = già scaduta).
/// Senza "oggi" usa la data reale; i test lo passano per avere
/// sempre lo stesso risultato, qualunque giorno vengano eseguiti.
int giorniRimanenti(Confezione c, {DateTime? oggi}) =>
    scadenzaEffettiva(c).difference(soloGiorno(oggi ?? DateTime.now())).inDays;

/// Trasforma i giorni rimanenti in uno stato, usando il preavviso
/// scelto nelle Impostazioni. Il giorno di scadenza è ancora utilizzabile.
StatoScadenza statoScadenza(
  Confezione c, {
  DateTime? oggi,
  required int giorniPreavviso,
}) {
  final giorni = giorniRimanenti(c, oggi: oggi);
  if (giorni < 0) return StatoScadenza.scaduto;
  if (giorni <= giorniPreavviso) return StatoScadenza.inScadenza;
  return StatoScadenza.ok;
}

/// Il testo dell'etichetta, es. "Scade tra 5 giorni".
String descrizioneScadenza(int giorni) {
  if (giorni < -1) return 'Scaduto da ${-giorni} giorni';
  if (giorni == -1) return 'Scaduto ieri';
  if (giorni == 0) return 'Scade oggi';
  if (giorni == 1) return 'Scade domani';
  return 'Scade tra $giorni giorni';
}

/// Quante confezioni ci sono in ogni stato (per i contatori dell'elenco).
Map<StatoScadenza, int> contaPerStato(
  Iterable<Confezione> confezioni, {
  required int giorniPreavviso,
  DateTime? oggi,
}) {
  final conteggi = {for (final stato in StatoScadenza.values) stato: 0};
  for (final c in confezioni) {
    final stato = statoScadenza(c, oggi: oggi, giorniPreavviso: giorniPreavviso);
    conteggi[stato] = conteggi[stato]! + 1;
  }
  return conteggi;
}
