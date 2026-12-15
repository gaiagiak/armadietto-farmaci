import 'package:flutter_riverpod/flutter_riverpod.dart';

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