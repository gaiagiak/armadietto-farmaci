import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/confezione.dart';
import '../../state/armadietto_provider.dart';
import '../../state/impostazioni_provider.dart';
import '../widgets/riga_confezione.dart';
import 'package:go_router/go_router.dart';

/// La schermata principale: l'elenco delle confezioni in uso,
/// dalla più vicina alla scadenza. Osserva i provider di Riverpod
/// e si ridisegna da sola quando l'armadietto cambia.
class ArmadiettoScreen extends ConsumerWidget {
  const ArmadiettoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // "watch": dammi il valore e ridisegnami quando cambia
    final confezioni = ref.watch(confezioniInUsoProvider);
    final giorniPreavviso = ref.watch(giorniPreavvisoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Armadietto')),
      body: confezioni.isEmpty
          ? const Center(child: Text('Il tuo armadietto è vuoto'))
          : ListView.separated(
              itemCount: confezioni.length,
              separatorBuilder: (context, i) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final confezione = confezioni[i];
                // Scorrendo la riga verso sinistra si elimina la confezione
                return Dismissible(
                  key: ValueKey(confezione.id),
                  direction: DismissDirection.endToStart,
                  background: const _SfondoElimina(),
                  onDismissed: (_) => _elimina(context, ref, confezione),
                  child: RigaConfezione(
                    confezione: confezione,
                    giorniPreavviso: giorniPreavviso,
                    onTap: () => context.go('/confezione/${confezione.id}'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _aggiungiDiProva(ref),
        icon: const Icon(Icons.add),
        label: const Text('Aggiungi'),
      ),
    );
  }

  /// Elimina la confezione e offre "Annulla" per rimetterla.
  void _elimina(BuildContext context, WidgetRef ref, Confezione confezione) {
    // "read": esegui un'azione, senza osservare
    final armadietto = ref.read(armadiettoProvider.notifier);
    armadietto.elimina(confezione.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${confezione.nome} eliminato'),
        action: SnackBarAction(
          label: 'Annulla',
          onPressed: () => armadietto.aggiungi(confezione),
        ),
      ),
    );
  }


  /// TEMPORANEO: aggiunge a turno tre tipi di confezione di prova
  /// (sciroppo ×2, pomata scaduta, compresse), finché non c'è la schermata Aggiungi.
  void _aggiungiDiProva(WidgetRef ref) {
    final oggi = DateTime.now();
    final quante = ref.read(armadiettoProvider).length;
    final prova = switch (quante % 3) {
      0 => Confezione(
          id: Confezione.nuovoId(),
          nomeLibero: 'Sciroppo di prova',
          scadenza: oggi.add(const Duration(days: 200)),
          quantita: 2,
        ),
      1 => Confezione(
          id: Confezione.nuovoId(),
          nomeLibero: 'Pomata scaduta',
          scadenza: oggi.subtract(const Duration(days: 3)),
        ),
      _ => Confezione(
          id: Confezione.nuovoId(),
          nomeLibero: 'Compresse di prova',
          scadenza: oggi.add(const Duration(days: 200)),
          quantita: 2,
          unitaTotali: 12,
          unitaRimaste: 2,
        ),
    };
    ref.read(armadiettoProvider.notifier).aggiungi(prova);
  }
}

/// Lo sfondo rosso con il cestino che compare mentre si scorre la riga.
class _SfondoElimina extends StatelessWidget {
  const _SfondoElimina();

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;
    return Container(
      color: colori.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Icon(Icons.delete_outline, color: colori.onErrorContainer),
    );
  }
}
