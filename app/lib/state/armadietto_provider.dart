import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/armadietto_repository.dart';
import '../models/confezione.dart';
import '../models/operazioni.dart';
import '../models/scadenza.dart';

/// Tiene lo stato dell'armadietto (la lista di tutte le confezioni)
/// e offre le azioni per modificarlo.
/// Ogni azione salva nel repository (ciò che resta)
/// e aggiorna lo state (ciò che si vede).
class ArmadiettoNotifier extends Notifier<List<Confezione>> {
  ArmadiettoRepository get _repository => ref.read(armadiettoRepositoryProvider);

  @override
  List<Confezione> build() => ref.watch(armadiettoRepositoryProvider).carica();

  Confezione _trova(String id) => state.firstWhere((c) => c.id == id);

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

  /// Apre una scatola: se ce ne sono più di una, la confezione si divide
  /// in due voci (vedi apriScatola), e vanno salvate entrambe.
  void segnaAperta(String id, {required DateTime data, required int giorni}) {
    final voci = apriScatola(_trova(id), data: data, giorni: giorni);
    for (final voce in voci) {
      _repository.salva(voce);
    }
    state = [
      for (final c in state)
        if (c.id == id) ...voci else c,
    ];
  }

  /// Segna l'uso di compresse o bustine.
  void segnaUso(String id, {int quante = 1}) =>
      aggiorna(usaUnita(_trova(id), quante: quante));

  void segnaFinita(String id) =>
      aggiorna(_trova(id).copyWith(finita: true));

  void elimina(String id) {
    _repository.elimina(id);
    state = state.where((c) => c.id != id).toList();
  }
}

/// Il provider: rende l'armadietto disponibile a tutta l'app.
final armadiettoProvider =
    NotifierProvider<ArmadiettoNotifier, List<Confezione>>(ArmadiettoNotifier.new);

/// Provider DERIVATO: le confezioni ancora in uso, ordinate per scadenza effettiva.
final confezioniInUsoProvider = Provider<List<Confezione>>((ref) {
  final tutte = ref.watch(armadiettoProvider);
  return tutte.where((c) => !c.finita).toList()
    ..sort((a, b) => scadenzaEffettiva(a).compareTo(scadenzaEffettiva(b)));
});