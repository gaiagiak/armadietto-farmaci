import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/impostazioni_repository.dart';

/// I giorni di preavviso per lo stato "in scadenza":
/// letti dal dispositivo all'avvio, modificabili dalle Impostazioni.
class GiorniPreavvisoNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(impostazioniRepositoryProvider).leggiGiorniPreavviso();

  void cambia(int giorni) {
    ref.read(impostazioniRepositoryProvider).salvaGiorniPreavviso(giorni);
    state = giorni;
  }
}

final giorniPreavvisoProvider =
    NotifierProvider<GiorniPreavvisoNotifier, int>(GiorniPreavvisoNotifier.new);

/// Il tema dell'app (chiaro, scuro o come il sistema), salvato sul dispositivo.
class TemaNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(impostazioniRepositoryProvider).leggiTema();

  void cambia(ThemeMode tema) {
    ref.read(impostazioniRepositoryProvider).salvaTema(tema);
    state = tema;
  }
}

final temaProvider =
    NotifierProvider<TemaNotifier, ThemeMode>(TemaNotifier.new);