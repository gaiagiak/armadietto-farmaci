import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:armadietto/data/armadietto_repository.dart';
import 'package:armadietto/models/confezione.dart';
import 'package:armadietto/state/armadietto_provider.dart';

/// Repository finto: tiene le confezioni in una mappa in memoria, senza Hive.
/// Estende quello vero e ne sostituisce i tre metodi.
class RepositoryFinto extends ArmadiettoRepository {
  final _dati = <String, Confezione>{};

  @override
  List<Confezione> carica() => _dati.values.toList();

  @override
  void salva(Confezione confezione) => _dati[confezione.id] = confezione;

  @override
  void elimina(String id) => _dati.remove(id);
}

/// Crea un "armadietto di prova" che usa il repository indicato.
ProviderContainer creaContainer(ArmadiettoRepository repository) =>
    ProviderContainer(
      overrides: [armadiettoRepositoryProvider.overrideWithValue(repository)],
    );

Confezione prova(String id, DateTime scadenza) =>
    Confezione(id: id, nomeLibero: 'Prova $id', scadenza: scadenza);

void main() {
  late ProviderContainer container;

  // Prima di ogni test: un armadietto nuovo, con un repository finto vuoto
  setUp(() => container = creaContainer(RepositoryFinto()));
  tearDown(() => container.dispose());

  test('aggiungi mette la confezione tra quelle in uso', () {
    container.read(armadiettoProvider.notifier).aggiungi(prova('x', DateTime(2030, 1, 1)));
    expect(container.read(confezioniInUsoProvider).map((c) => c.id), ['x']);
  });

  test('una confezione finita sparisce dalle confezioni in uso', () {
    final armadietto = container.read(armadiettoProvider.notifier);
    armadietto.aggiungi(prova('x', DateTime(2030, 1, 1)));
    armadietto.segnaFinita('x');
    expect(container.read(confezioniInUsoProvider), isEmpty);
    // ma resta nell'armadietto, segnata come finita
    expect(container.read(armadiettoProvider).single.finita, isTrue);
  });

  test('le confezioni in uso sono ordinate per scadenza', () {
    final armadietto = container.read(armadiettoProvider.notifier);
    armadietto.aggiungi(prova('b', DateTime(2031, 1, 1)));
    armadietto.aggiungi(prova('a', DateTime(2030, 1, 1)));
    armadietto.aggiungi(prova('c', DateTime(2032, 1, 1)));
    final ordine = container.read(confezioniInUsoProvider).map((c) => c.id);
    expect(ordine, ['a', 'b', 'c']);
  });

  test('elimina toglie la confezione', () {
    final armadietto = container.read(armadiettoProvider.notifier);
    armadietto.aggiungi(prova('x', DateTime(2030, 1, 1)));
    armadietto.elimina('x');
    expect(container.read(armadiettoProvider), isEmpty);
  });

  test('i dati sopravvivono a un riavvio', () {
    // Lo stesso repository, usato da due "avvii" diversi dell'app
    final repository = RepositoryFinto();

    final primoAvvio = creaContainer(repository);
    final armadietto = primoAvvio.read(armadiettoProvider.notifier);
    armadietto.aggiungi(prova('x', DateTime(2030, 1, 1)));
    armadietto.segnaFinita('x');
    primoAvvio.dispose(); // l'app si chiude

    final secondoAvvio = creaContainer(repository); // l'app si riapre
    expect(secondoAvvio.read(armadiettoProvider).single.finita, isTrue);
    secondoAvvio.dispose();
  });

  test('aprire una confezione da tre crea due voci, entrambe salvate', () {
    final repository = RepositoryFinto();
    final primoAvvio = creaContainer(repository);
    primoAvvio.read(armadiettoProvider.notifier).aggiungi(Confezione(
        id: 'x', nomeLibero: 'Sciroppo', scadenza: DateTime(2030, 1, 1), quantita: 3));
    primoAvvio
        .read(armadiettoProvider.notifier)
        .segnaAperta('x', data: DateTime(2026, 12, 19), giorni: 7);
    primoAvvio.dispose();

    // Dopo il "riavvio" le voci devono essere due, lette dal repository
    final secondoAvvio = creaContainer(repository);
    final voci = secondoAvvio.read(armadiettoProvider);
    expect(voci.length, 2);
    expect(voci.where((c) => c.aperta).single.quantita, 1);
    expect(voci.where((c) => !c.aperta).single.quantita, 2);
    secondoAvvio.dispose();
  });

  test('segnaUso toglie una compressa', () {
    final armadietto = container.read(armadiettoProvider.notifier);
    armadietto.aggiungi(Confezione(
        id: 'm', nomeLibero: 'Moment', scadenza: DateTime(2030, 1, 1),
        unitaTotali: 12, unitaRimaste: 8));
    armadietto.segnaUso('m');
    expect(container.read(armadiettoProvider).single.unitaRimaste, 7);
  });
}