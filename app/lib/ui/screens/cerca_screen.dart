import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/catalogo_provider.dart';
import '../formati.dart';

/// La ricerca nel catalogo AIFA.
/// (Prima versione: mostra solo se il catalogo è pronto.)
class CercaScreen extends ConsumerWidget {
  const CercaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogo = ref.watch(catalogoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cerca un farmaco')),
      // .when: una funzione per ognuno dei tre casi
      body: catalogo.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              CircularProgressIndicator(),
              Text('Scarico l\'elenco dei farmaci AIFA…'),
            ],
          ),
        ),
        error: (errore, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                const Icon(Icons.cloud_off, size: 48),
                const Text(
                  'Non riesco a scaricare l\'elenco dei farmaci.\n'
                  'Controlla la connessione e riprova.',
                  textAlign: TextAlign.center,
                ),
                FilledButton(
                  onPressed: () => ref.invalidate(catalogoProvider),
                  child: const Text('Riprova'),
                ),
              ],
            ),
          ),
        ),
        data: (catalogo) => Center(
          child: Text(
            '${catalogo.farmaci.length} confezioni\n'
            'dati AIFA del ${dataEstesa(DateTime.parse(catalogo.aggiornato))}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}