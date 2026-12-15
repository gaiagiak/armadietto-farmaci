import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/armadietto_provider.dart';
import '../../state/impostazioni_provider.dart';
import '../widgets/etichetta_scadenza.dart';

/// La pagina di una singola confezione.
/// Riceve solo l'id (dall'indirizzo) e cerca la confezione nell'armadietto:
/// così funziona anche se la pagina viene aperta direttamente dall'URL.
class DettaglioScreen extends ConsumerWidget {
  final String id;

  const DettaglioScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Cerca la confezione con questo id; null se non esiste
    final confezione =
        ref.watch(armadiettoProvider).where((c) => c.id == id).firstOrNull;
    final giorniPreavviso = ref.watch(giorniPreavvisoProvider);

    // Indirizzo sbagliato, o confezione eliminata
    if (confezione == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Confezione')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              const Text('Questa confezione non è nell\'armadietto.'),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Torna all\'armadietto'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(confezione.nome)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            EtichettaScadenza(
              confezione: confezione,
              giorniPreavviso: giorniPreavviso,
            ),
            Text(confezione.farmaco?.confezione ?? 'Inserito a mano'),
            // Azioni provvisorie: nella versione completa ci saranno le scelte vere
            if (!confezione.aperta)
              OutlinedButton.icon(
                onPressed: () => ref
                    .read(armadiettoProvider.notifier)
                    .segnaAperta(confezione.id, data: DateTime.now(), giorni: 28),
                icon: const Icon(Icons.lock_open),
                label: const Text('Segna come aperta oggi (28 giorni)'),
              ),
            FilledButton.tonalIcon(
              onPressed: () {
                ref.read(armadiettoProvider.notifier).segnaFinita(confezione.id);
                context.go('/'); // torna all'elenco
              },
              icon: const Icon(Icons.check),
              label: const Text('Segna come finita'),
            ),
          ],
        ),
      ),
    );
  }
}