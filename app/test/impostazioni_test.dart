import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'package:armadietto/data/impostazioni_repository.dart';
import 'package:armadietto/state/impostazioni_provider.dart';

/// Repository finto: ricorda il valore in una variabile, senza Hive.
class ImpostazioniFinte extends ImpostazioniRepository {
  int? _giorni; // null = mai cambiato
  ThemeMode _tema = ThemeMode.system;

  @override
  ThemeMode leggiTema() => _tema;

  @override
  void salvaTema(ThemeMode tema) => _tema = tema;

  @override
  int leggiGiorniPreavviso() =>
      _giorni ?? ImpostazioniRepository.giorniPreavvisoPredefiniti;

  @override
  void salvaGiorniPreavviso(int giorni) => _giorni = giorni;
}

ProviderContainer creaContainer(ImpostazioniRepository repository) =>
    ProviderContainer(
      overrides: [impostazioniRepositoryProvider.overrideWithValue(repository)],
    );

void main() {
  test('senza impostazioni salvate vale il predefinito', () {
    final container = creaContainer(ImpostazioniFinte());
    expect(container.read(giorniPreavvisoProvider), 30);
    container.dispose();
  });

  test('cambia aggiorna il valore', () {
    final container = creaContainer(ImpostazioniFinte());
    container.read(giorniPreavvisoProvider.notifier).cambia(15);
    expect(container.read(giorniPreavvisoProvider), 15);
    container.dispose();
  });

  test('il valore cambiato sopravvive a un riavvio', () {
    final repository = ImpostazioniFinte();

    final primoAvvio = creaContainer(repository);
    primoAvvio.read(giorniPreavvisoProvider.notifier).cambia(7);
    primoAvvio.dispose();

    final secondoAvvio = creaContainer(repository);
    expect(secondoAvvio.read(giorniPreavvisoProvider), 7);
    secondoAvvio.dispose();
  });

    test('il tema parte da "sistema" e sopravvive a un riavvio', () {
    final repository = ImpostazioniFinte();

    final primoAvvio = creaContainer(repository);
    expect(primoAvvio.read(temaProvider), ThemeMode.system);
    primoAvvio.read(temaProvider.notifier).cambia(ThemeMode.dark);
    primoAvvio.dispose();

    final secondoAvvio = creaContainer(repository);
    expect(secondoAvvio.read(temaProvider), ThemeMode.dark);
    secondoAvvio.dispose();
  });
}