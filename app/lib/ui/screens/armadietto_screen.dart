import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/confezione.dart';
import '../../models/scadenza.dart';
import '../../state/armadietto_provider.dart';
import '../../state/impostazioni_provider.dart';
import '../tema.dart';
import '../widgets/larghezza_massima.dart';
import '../widgets/riga_confezione.dart';

/// La schermata principale: i contatori e l'elenco delle confezioni in uso,
/// dalla più vicina alla scadenza.
class ArmadiettoScreen extends ConsumerWidget {
  const ArmadiettoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final confezioni = ref.watch(confezioniInUsoProvider);
    final giorniPreavviso = ref.watch(giorniPreavvisoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Il tuo armadietto'),
        actions: [
          IconButton(
            tooltip: 'Cerca un farmaco',
            icon: const Icon(Icons.search),
            onPressed: () => context.go('/cerca'),
          ),
          IconButton(
            tooltip: 'Impostazioni',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/impostazioni'),
          ),
        ],
      ),
      // La lista occupa tutta la finestra; i contenuti dentro sono centrati
      // con LarghezzaMassima, così su schermi larghi le righe non si allungano.
      body: confezioni.isEmpty
          ? const _ArmadiettoVuoto()
          : ListView(
              padding: const EdgeInsets.only(bottom: 96), // spazio per "Aggiungi"
              children: [
                _Riepilogo(
                  conteggi: contaPerStato(
                    confezioni,
                    giorniPreavviso: giorniPreavviso,
                  ),
                ),
                LarghezzaMassima(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    child: Text(
                      'Ordinati per scadenza',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ),
                for (final confezione in confezioni)
                  LarghezzaMassima(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      // Scorrendo la card verso sinistra si elimina la confezione
                      child: Dismissible(
                        key: ValueKey(confezione.id),
                        direction: DismissDirection.endToStart,
                        background: const _SfondoElimina(),
                        onDismissed: (_) => _elimina(context, ref, confezione),
                        child: RigaConfezione(
                          confezione: confezione,
                          giorniPreavviso: giorniPreavviso,
                          onTap: () => context.go('/confezione/${confezione.id}'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/aggiungi'),
        icon: const Icon(Icons.add),
        label: const Text('Aggiungi'),
      ),
    );
  }

  /// Elimina la confezione e offre "Annulla" per rimetterla.
  void _elimina(BuildContext context, WidgetRef ref, Confezione confezione) {
    final armadietto = ref.read(armadiettoProvider.notifier);
    armadietto.elimina(confezione.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        persist: false, // si chiude da sola anche se ha l'azione "Annulla"
        duration: const Duration(seconds: 4),
        content: Text('${confezione.nome} eliminato'),
        action: SnackBarAction(
          label: 'Annulla',
          onPressed: () => armadietto.aggiungi(confezione),
        ),
      ),
    );
  }
}

/// La parte alta: il prolungamento menta dell'intestazione, con sopra
/// la card dei contatori che "galleggia" a metà, come nella bozza.
class _Riepilogo extends StatelessWidget {
  final Map<StatoScadenza, int> conteggi;

  const _Riepilogo({required this.conteggi});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // La striscia menta resta a tutta larghezza, come l'AppBar
        Container(
          height: 32,
          decoration: BoxDecoration(
            color: coloreIntestazione(Theme.of(context).brightness),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
        ),
        // La card dei contatori invece è centrata come le righe
        LarghezzaMassima(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Card(
              elevation: 3, // più "in alto" delle righe: ombra più marcata
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    for (final stato in const [
                      StatoScadenza.scaduto,
                      StatoScadenza.inScadenza,
                      StatoScadenza.ok,
                    ])
                      Expanded(
                        child: _Contatore(
                          stato: stato,
                          numero: conteggi[stato] ?? 0,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un contatore: icona, numero ed etichetta, nel colore dello stato.
class _Contatore extends StatelessWidget {
  final StatoScadenza stato;
  final int numero;

  const _Contatore({required this.stato, required this.numero});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colore = coloriScadenza(stato, tema.brightness).testo;
    final etichetta = switch (stato) {
      StatoScadenza.scaduto => 'Scaduti',
      StatoScadenza.inScadenza => 'In scadenza',
      StatoScadenza.ok => 'A posto',
    };

    // Per i lettori di schermo: "2 In scadenza" letto come una frase sola
    return Semantics(
      label: '$numero $etichetta',
      excludeSemantics: true,
      child: Column(
        spacing: 4,
        children: [
          Icon(iconaScadenza(stato), color: colore, size: 20),
          Text(
            '$numero',
            style: tema.textTheme.headlineSmall
                ?.copyWith(color: colore, fontWeight: FontWeight.w700),
          ),
          Text(etichetta, style: tema.textTheme.labelSmall),
        ],
      ),
    );
  }
}

/// Lo stato vuoto: invece di una scritta sola, un invito a iniziare.
class _ArmadiettoVuoto extends StatelessWidget {
  const _ArmadiettoVuoto();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(Icons.medication_outlined,
                size: 56, color: tema.colorScheme.primary),
            Text('Il tuo armadietto è vuoto', style: tema.textTheme.titleMedium),
            const Text(
              'Aggiungi la prima confezione con il pulsante qui sotto, '
              'oppure cercala nell\'elenco dei farmaci AIFA.',
              textAlign: TextAlign.center,
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/cerca'),
              icon: const Icon(Icons.search),
              label: const Text('Cerca un farmaco'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lo sfondo rosso con il cestino che compare mentre si scorre la card.
class _SfondoElimina extends StatelessWidget {
  const _SfondoElimina();

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colori.errorContainer,
        borderRadius: BorderRadius.circular(20), // come gli angoli della card
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Icon(Icons.delete_outline, color: colori.onErrorContainer),
    );
  }
}