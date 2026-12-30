import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';

import 'nomi_box.dart';

/// Legge e salva le impostazioni dell'utente nel box "impostazioni".
class ImpostazioniRepository {
  static const giorniPreavvisoPredefiniti = 30;
  static const _chiaveGiorniPreavviso = 'giorniPreavviso';

  Box get _box => Hive.box(boxImpostazioni);

  /// Se l'utente non l'ha mai cambiato, vale il predefinito (30).
  int leggiGiorniPreavviso() => _box.get(
        _chiaveGiorniPreavviso,
        defaultValue: giorniPreavvisoPredefiniti,
      ) as int;

  void salvaGiorniPreavviso(int giorni) =>
      _box.put(_chiaveGiorniPreavviso, giorni);
  
  static const _chiaveTema = 'tema';

  ThemeMode leggiTema() {
    final nome = _box.get(_chiaveTema) as String?;
    return ThemeMode.values.where((t) => t.name == nome).firstOrNull ?? ThemeMode.system;
  }

  void salvaTema(ThemeMode tema) => _box.put(_chiaveTema, tema.name);
}

final impostazioniRepositoryProvider =
    Provider<ImpostazioniRepository>((ref) => ImpostazioniRepository());