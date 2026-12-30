import 'package:flutter_test/flutter_test.dart';

// Sostituisci "armadietto" con il nome del tuo progetto (prima riga di pubspec.yaml)
import 'package:armadietto/models/confezione.dart';
import 'package:armadietto/models/scadenza.dart';

void main() {
  // Il "giorno di oggi" dei test: sempre lo stesso, così i risultati non cambiano
  final oggi = DateTime(2026, 12, 10);

  // Piccola funzione di comodo per creare confezioni di prova
  Confezione conf({
    required DateTime scadenza,
    DateTime? aperta,
    int? giorni,
  }) =>
      Confezione(
        id: 'test',
        nomeLibero: 'Prova',
        scadenza: scadenza,
        dataApertura: aperta,
        giorniDopoApertura: giorni,
      );

  group('scadenzaEffettiva', () {
    test('confezione chiusa: vale la data stampata', () {
      final c = conf(scadenza: DateTime(2027, 1, 15));
      expect(scadenzaEffettiva(c), DateTime.utc(2027, 1, 15));
    });

    test('collirio aperto: vince la fine della validità', () {
      final c = conf(
        scadenza: DateTime(2028, 3, 31),
        aperta: DateTime(2026, 12, 1),
        giorni: 28,
      );
      expect(scadenzaEffettiva(c), DateTime.utc(2026, 12, 29));
    });

    test('sciroppo aperto vicino alla scadenza: vince la data stampata', () {
      final c = conf(
        scadenza: DateTime(2027, 1, 10),
        aperta: DateTime(2026, 12, 1),
        giorni: 90,
      );
      expect(scadenzaEffettiva(c), DateTime.utc(2027, 1, 10));
    });

    test('aperta ma senza giorni di validità: vale la data stampata', () {
      final c = conf(scadenza: DateTime(2027, 6, 30), aperta: DateTime(2026, 12, 1));
      expect(scadenzaEffettiva(c), DateTime.utc(2027, 6, 30));
    });

    test('la validità attraversa il cambio di anno', () {
      final c = conf(
        scadenza: DateTime(2028, 1, 1),
        aperta: DateTime(2026, 12, 20),
        giorni: 28,
      );
      expect(scadenzaEffettiva(c), DateTime.utc(2027, 1, 17));
    });
  });

  group('statoScadenza (preavviso 30 giorni)', () {
    StatoScadenza stato(Confezione c) =>
        statoScadenza(c, oggi: oggi, giorniPreavviso: 30);

    test('scaduta da 10 giorni', () {
      expect(stato(conf(scadenza: DateTime(2026, 11, 30))), StatoScadenza.scaduto);
    });

    test('scade oggi: non è ancora scaduta', () {
      expect(stato(conf(scadenza: DateTime(2026, 12, 10))), StatoScadenza.inScadenza);
    });

    test('esattamente al limite del preavviso: in scadenza', () {
      expect(stato(conf(scadenza: DateTime(2027, 1, 9))), StatoScadenza.inScadenza);
    });

    test('un giorno oltre il preavviso: ok', () {
      expect(stato(conf(scadenza: DateTime(2027, 1, 10))), StatoScadenza.ok);
    });
  });

  group('descrizioneScadenza', () {
    test('testi delle etichette', () {
      expect(descrizioneScadenza(5), 'Scade tra 5 giorni');
      expect(descrizioneScadenza(1), 'Scade domani');
      expect(descrizioneScadenza(0), 'Scade oggi');
      expect(descrizioneScadenza(-1), 'Scaduto ieri');
      expect(descrizioneScadenza(-3), 'Scaduto da 3 giorni');
    });
  });

  group('Confezione', () {
    test('toJson e fromJson restituiscono gli stessi dati', () {
      final originale = Confezione(
        id: 'c_1',
        nomeLibero: 'Vitamina C',
        scadenza: DateTime(2027, 9, 30),
        quantita: 2,
        dataApertura: DateTime(2026, 12, 1),
        giorniDopoApertura: 60,
        unitaTotali: 20,
        unitaRimaste: 14,
      );
      final copia = Confezione.fromJson(originale.toJson());
      expect(copia.toJson(), originale.toJson());
    });

    test('copyWith cambia solo i campi indicati', () {
      final chiusa = conf(scadenza: DateTime(2027, 1, 15));
      final aperta = chiusa.copyWith(dataApertura: DateTime(2026, 12, 10), giorniDopoApertura: 28);
      expect(chiusa.aperta, isFalse); // l'originale non cambia
      expect(aperta.aperta, isTrue);
      expect(aperta.scadenza, chiusa.scadenza);
    });
  
      test('i dati salvati prima delle unità si leggono ancora', () {
      // Una confezione salvata con la versione precedente dell'app
      final vecchia = {'id': 'c_1', 'nomeLibero': 'Collirio', 'scadenza': '2027-01-01'};
      final c = Confezione.fromJson(vecchia);
      expect(c.unitaRimaste, isNull);
      expect(c.contabile, isFalse);
      expect(c.quantita, 1);
    });
  });

    test('contaPerStato conta le confezioni in ogni stato', () {
    final conteggi = contaPerStato(
      [
        conf(scadenza: DateTime(2026, 11, 30)), // scaduta
        conf(scadenza: DateTime(2026, 12, 20)), // in scadenza
        conf(scadenza: DateTime(2027, 6, 30)), // a posto
        conf(scadenza: DateTime(2027, 8, 31)), // a posto
      ],
      giorniPreavviso: 30,
      oggi: oggi,
    );
    expect(conteggi[StatoScadenza.scaduto], 1);
    expect(conteggi[StatoScadenza.inScadenza], 1);
    expect(conteggi[StatoScadenza.ok], 2);
  });
}
