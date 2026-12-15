import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Sostituisci "armadietto" con il nome del tuo progetto (prima riga di pubspec.yaml)
import 'package:armadietto/models/confezione.dart';
import 'package:armadietto/models/scadenza.dart';
import 'package:armadietto/state/armadietto_provider.dart';

void main() {
  // Un ProviderContainer è un "armadietto di prova" senza interfaccia:
  // si leggono e si modificano i provider come farebbe l'app.
  late ProviderContainer container;

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  Confezione prova(String id, DateTime scadenza) =>
      Confezione(id: id, nomeLibero: 'Prova $id', scadenza: scadenza);

  test('aggiungi mette la confezione tra quelle in uso', () {
    final prima = container.read(confezioniInUsoProvider).length;
    container.read(armadiettoProvider.notifier).aggiungi(prova('x', DateTime(2030, 1, 1)));
    expect(container.read(confezioniInUsoProvider).length, prima + 1);
  });

  test('una confezione finita sparisce dalle confezioni in uso', () {
    final armadietto = container.read(armadiettoProvider.notifier);
    armadietto.aggiungi(prova('x', DateTime(2030, 1, 1)));
    final prima = container.read(confezioniInUsoProvider).length;
    armadietto.segnaFinita('x');
    expect(container.read(confezioniInUsoProvider).length, prima - 1);
    // ma resta nell'armadietto, segnata come finita
    expect(container.read(armadiettoProvider).any((c) => c.id == 'x' && c.finita), isTrue);
  });

  test('le confezioni in uso sono ordinate per scadenza effettiva', () {
    final inUso = container.read(confezioniInUsoProvider);
    for (var i = 1; i < inUso.length; i++) {
      final precedente = scadenzaEffettiva(inUso[i - 1]);
      final attuale = scadenzaEffettiva(inUso[i]);
      expect(precedente.isAfter(attuale), isFalse);
    }
  });

  test('elimina toglie la confezione', () {
    final armadietto = container.read(armadiettoProvider.notifier);
    armadietto.aggiungi(prova('x', DateTime(2030, 1, 1)));
    armadietto.elimina('x');
    expect(container.read(armadiettoProvider).any((c) => c.id == 'x'), isFalse);
  });
}
