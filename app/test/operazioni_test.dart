import 'package:flutter_test/flutter_test.dart';

import 'package:armadietto/models/confezione.dart';
import 'package:armadietto/models/operazioni.dart';

void main() {
  final oggi = DateTime(2026, 12, 19);
  final scadenza = DateTime(2028, 6, 30);

  group('apriScatola', () {
    test('una sola confezione: diventa aperta, stesso id', () {
      final c = Confezione(id: 'a', nomeLibero: 'Collirio', scadenza: scadenza);
      final voci = apriScatola(c, data: oggi, giorni: 28);
      expect(voci.length, 1);
      expect(voci.single.aperta, isTrue);
      expect(voci.single.id, 'a');
      expect(voci.single.giorniDopoApertura, 28);
    });

    test('tre confezioni: una aperta (stesso id) e due chiuse (id nuovo)', () {
      final c = Confezione(
          id: 'b', nomeLibero: 'Sciroppo', scadenza: scadenza, quantita: 3);
      final voci = apriScatola(c, data: oggi, giorni: 7);
      expect(voci.length, 2);
      final aperta = voci.firstWhere((v) => v.aperta);
      final chiuse = voci.firstWhere((v) => !v.aperta);
      expect(aperta.id, 'b');
      expect(aperta.quantita, 1);
      expect(chiuse.id, isNot('b'));
      expect(chiuse.quantita, 2);
    });

    test('già aperta: resta uguale', () {
      final c = Confezione(
          id: 'c', nomeLibero: 'Pomata', scadenza: scadenza,
          dataApertura: DateTime(2026, 12, 1), giorniDopoApertura: 90);
      final voci = apriScatola(c, data: oggi, giorni: 28);
      expect(voci.single.dataApertura, DateTime(2026, 12, 1));
    });
  });

  group('usaUnita', () {
    Confezione compresse({int quantita = 1, required int rimaste}) => Confezione(
        id: 'm', nomeLibero: 'Moment', scadenza: scadenza,
        quantita: quantita, unitaTotali: 12, unitaRimaste: rimaste);

    test('una compressa in meno', () {
      expect(usaUnita(compresse(rimaste: 8)).unitaRimaste, 7);
    });

    test('ultima compressa dell\'ultima scatola: confezione finita', () {
      final dopo = usaUnita(compresse(rimaste: 1));
      expect(dopo.unitaRimaste, 0);
      expect(dopo.finita, isTrue);
    });

    test('ultima compressa ma c\'è un\'altra scatola: si passa alla successiva', () {
      final dopo = usaUnita(compresse(quantita: 2, rimaste: 1));
      expect(dopo.quantita, 1);
      expect(dopo.unitaRimaste, 12);
      expect(dopo.finita, isFalse);
    });

    test('non contabile: resta uguale', () {
      final sciroppo = Confezione(id: 's', nomeLibero: 'Sciroppo', scadenza: scadenza);
      expect(usaUnita(sciroppo).unitaRimaste, isNull);
    });

    test('descrizione delle unità', () {
      expect(descrizioneUnita(compresse(rimaste: 8)), '8 di 12 rimaste');
    });
  });
}