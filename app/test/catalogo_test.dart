import 'package:flutter_test/flutter_test.dart';

import 'package:armadietto/models/catalogo.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:armadietto/data/catalogo_repository.dart';
import 'package:armadietto/state/catalogo_provider.dart';

/// Repository finto: niente rete, niente Hive. Conta quante volte "scarica".
class CatalogoFinto extends CatalogoRepository {
  final Catalogo daScaricare;
  Catalogo? salvato;
  int scaricamenti = 0;

  CatalogoFinto(this.daScaricare);

  @override
  Catalogo? leggi() => salvato;

  @override
  Future<Catalogo> scarica() async {
    scaricamenti++;
    salvato = daScaricare;
    return daScaricare;
  }
}
void main() {
  // Un piccolo catalogo con la stessa forma di farmaci.json
  final json = {
    'aggiornato': '2026-12-04',
    'fonte': 'AIFA',
    'licenza': 'CC-BY 4.0',
    'totale': 2,
    'farmaci': [
      {
        'aic': '012745093', 'nome': 'TACHIPIRINA',
        'confezione': '500 mg compresse, 20 compresse',
        'principioAttivo': 'Paracetamolo', 'azienda': 'Angelini',
        'forma': 'Compressa', 'daAprire': false,
        'foglioIllustrativo': 'https://esempio.it/1.pdf',
      },
      {
        'aic': '025300077', 'nome': 'EUSTAMYL',
        'confezione': '0,5 mg/ml collirio, 10 ml',
        'principioAttivo': 'Ketotifene', 'azienda': 'Esempio',
        'forma': 'Collirio, soluzione', 'daAprire': true,
        'foglioIllustrativo': 'https://esempio.it/2.pdf',
      },
    ],
  };

  test('fromJson legge metadati e farmaci', () {
    final catalogo = Catalogo.fromJson(json);
    expect(catalogo.aggiornato, '2026-12-04');
    expect(catalogo.farmaci.length, 2);
    expect(catalogo.farmaci.first.nome, 'TACHIPIRINA');
  });

  group('cerca', () {
    final catalogo = Catalogo.fromJson(json);

    test('per nome, senza badare alle maiuscole', () {
      expect(catalogo.cerca('tachi').single.nome, 'TACHIPIRINA');
    });

    test('per principio attivo', () {
      expect(catalogo.cerca('ketotif').single.nome, 'EUSTAMYL');
    });

    test('con meno di 2 lettere non cerca', () {
      expect(catalogo.cerca('t'), isEmpty);
    });

    test('più parole: nome e dosaggio, in qualsiasi ordine', () {
      expect(catalogo.cerca('tachipirina 500').single.nome, 'TACHIPIRINA');
      expect(catalogo.cerca('500 tachipirina').single.nome, 'TACHIPIRINA');
      expect(catalogo.cerca('tachipirina 1000'), isEmpty);
    });
  });

    test('la prima volta scarica, poi usa il catalogo salvato', () async {
    final repository = CatalogoFinto(Catalogo.fromJson(json));
    ProviderContainer avvio() => ProviderContainer(
          overrides: [catalogoRepositoryProvider.overrideWithValue(repository)],
        );

    final primo = avvio();
    final catalogo = await primo.read(catalogoProvider.future);
    expect(catalogo.farmaci.length, 2);
    expect(repository.scaricamenti, 1);
    primo.dispose();

    // Al secondo avvio il catalogo è già salvato: niente download
    final secondo = avvio();
    await secondo.read(catalogoProvider.future);
    expect(repository.scaricamenti, 1);
    secondo.dispose();
  });

    test('unità lette dalla descrizione', () {
    expect(unitaDallaDescrizione('500 mg compresse, 20 compresse'), 20);
    expect(unitaDallaDescrizione('875 mg + 125 mg 12 compresse rivestite'), 12);
    expect(unitaDallaDescrizione('250 mg granulato, 10 bustine'), 10);
    expect(unitaDallaDescrizione('0,5 mg/ml collirio, 10 ml'), isNull);
  });

  
}