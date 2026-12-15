import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dati_di_prova.dart';
import '../models/confezione.dart';
import '../models/scadenza.dart';

/// Tiene lo stato dell'armadietto (la lista di tutte le confezioni)
/// e offre le azioni per modificarlo. È il "service" dell'armadietto.
class ArmadiettoNotifier extends Notifier<List<Confezione>> {
  /// Lo stato iniziale. Per ora i dati di prova; poi li leggerà da Hive.
  @override
  List<Confezione> build() => datiDiProva();

  void aggiungi(Confezione nuova) {
    // Non si modifica la lista esistente: se ne crea una nuova.
    // Assegnare "state" avvisa tutti i widget che lo osservano.
    state = [...state, nuova];
  }

  void aggiorna(Confezione aggiornata) {
    // Nuova lista: uguale a prima, ma con la confezione aggiornata al suo posto
    state = [
      for (final c in state)
        if (c.id == aggiornata.id) aggiornata else c,
    ];
  }

  void segnaAperta(String id, {required DateTime data, required int giorni}) {
    final confezione = state.firstWhere((c) => c.id == id);
    aggiorna(confezione.copyWith(dataApertura: data, giorniDopoApertura: giorni));
  }

  void segnaFinita(String id) {
    final confezione = state.firstWhere((c) => c.id == id);
    aggiorna(confezione.copyWith(finita: true));
  }

  void elimina(String id) {
    state = state.where((c) => c.id != id).toList();
  }
}

/// Il provider: rende l'armadietto disponibile a tutta l'app.
final armadiettoProvider =
    NotifierProvider<ArmadiettoNotifier, List<Confezione>>(ArmadiettoNotifier.new);

/// Provider DERIVATO: le confezioni ancora in uso, ordinate per scadenza effettiva.
/// Si ricalcola da solo ogni volta che l'armadietto cambia.
final confezioniInUsoProvider = Provider<List<Confezione>>((ref) {
  final tutte = ref.watch(armadiettoProvider);
  return tutte.where((c) => !c.finita).toList()
    ..sort((a, b) => scadenzaEffettiva(a).compareTo(scadenzaEffettiva(b)));
});
