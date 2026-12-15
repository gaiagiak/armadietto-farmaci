import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/armadietto_repository.dart';
import '../models/confezione.dart';
import '../models/scadenza.dart';

/// Tiene lo stato dell'armadietto (la lista di tutte le confezioni)
/// e offre le azioni per modificarlo.
/// Ogni azione fa due cose insieme: salva nel repository (ciò che resta)
/// e aggiorna lo state (ciò che si vede).
class ArmadiettoNotifier extends Notifier<List<Confezione>> {
  ArmadiettoRepository get _repository => ref.read(armadiettoRepositoryProvider);

  @override
  List<Confezione> build() => ref.watch(armadiettoRepositoryProvider).carica();

  void aggiungi(Confezione nuova) {
    _repository.salva(nuova);
    state = [...state, nuova];
  }

  void aggiorna(Confezione aggiornata) {
    _repository.salva(aggiornata);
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
    _repository.elimina(id);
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