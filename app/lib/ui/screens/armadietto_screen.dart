import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/confezione.dart';
import '../../state/armadietto_provider.dart';
import '../../state/impostazioni_provider.dart';
import '../widgets/riga_confezione.dart';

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
                    onTap: () => _mostraAzioni(context, ref, confezione),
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

  /// TEMPORANEO: un pannello con due azioni, finché non c'è il Dettaglio.
  void _mostraAzioni(BuildContext context, WidgetRef ref, Confezione confezione) {
    final armadietto = ref.read(armadiettoProvider.notifier);
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(confezione.nome),
              subtitle: const Text('Azioni di prova: poi ci sarà il Dettaglio'),
            ),
            if (!confezione.aperta)
              ListTile(
                leading: const Icon(Icons.lock_open),
                title: const Text('Segna come aperta oggi (28 giorni)'),
                onTap: () {
                  armadietto.segnaAperta(confezione.id, data: DateTime.now(), giorni: 28);
                  Navigator.pop(context); // chiude il pannello
                },
              ),
            ListTile(
              leading: const Icon(Icons.check),
              title: const Text('Segna come finita'),
              onTap: () {
                armadietto.segnaFinita(confezione.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// TEMPORANEO: aggiunge una confezione finta, finché non c'è la schermata Aggiungi.
  void _aggiungiDiProva(WidgetRef ref) {
    ref.read(armadiettoProvider.notifier).aggiungi(
          Confezione(
            id: Confezione.nuovoId(),
            nomeLibero: 'Confezione di prova',
            scadenza: DateTime.now().add(const Duration(days: 10)),
          ),
        );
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
