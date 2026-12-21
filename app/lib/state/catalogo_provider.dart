import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalogo_repository.dart';
import '../models/catalogo.dart';

/// Il catalogo AIFA. È asincrono: la prima volta va scaricato dalla rete.
/// Lo stato è un AsyncValue: in caricamento, errore, oppure pronto (data).
class CatalogoNotifier extends AsyncNotifier<Catalogo> {
  @override
  Future<Catalogo> build() async {
    final repository = ref.watch(catalogoRepositoryProvider);
    // Se è già sul dispositivo lo uso subito, altrimenti lo scarico
    return repository.leggi() ?? await repository.scarica();
  }

  /// Scarica di nuovo il catalogo (servirà nelle Impostazioni).
  Future<void> aggiorna() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(catalogoRepositoryProvider).scarica(),
    );
  }
}

final catalogoProvider =
    AsyncNotifierProvider<CatalogoNotifier, Catalogo>(CatalogoNotifier.new);