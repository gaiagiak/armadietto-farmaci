import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;

import '../models/catalogo.dart';
import 'nomi_box.dart';

/// Scarica il catalogo AIFA da GitHub Pages e lo conserva sul dispositivo.
class CatalogoRepository {
  static const indirizzo =
      'https://gaiagiak.github.io/armadietto-farmaci/dati/farmaci.json';
  static const _chiave = 'json';

  Box get _box => Hive.box(boxCatalogo);

  /// Il catalogo salvato sul dispositivo, o null se non è mai stato scaricato.
  Catalogo? leggi() {
    final testo = _box.get(_chiave) as String?;
    if (testo == null) return null;
    return Catalogo.fromJson(jsonDecode(testo) as Map<String, dynamic>);
  }

  /// Scarica il catalogo e, se è valido, lo salva sul dispositivo.
  Future<Catalogo> scarica() async {
    final risposta = await http.get(Uri.parse(indirizzo));
    if (risposta.statusCode != 200) {
      throw Exception('Download non riuscito (codice ${risposta.statusCode})');
    }
    final testo = utf8.decode(risposta.bodyBytes);
    // Prima lo leggo (se il file è rovinato, fromJson dà errore e non salvo niente)
    final catalogo =
        Catalogo.fromJson(jsonDecode(testo) as Map<String, dynamic>);
    await _box.put(_chiave, testo);
    return catalogo;
  }
}

final catalogoRepositoryProvider =
    Provider<CatalogoRepository>((ref) => CatalogoRepository());