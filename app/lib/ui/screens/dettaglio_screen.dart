import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/confezione.dart';
import '../../models/operazioni.dart';
import '../../models/scadenza.dart';
import '../../state/armadietto_provider.dart';
import '../../state/impostazioni_provider.dart';
import '../formati.dart';
import '../widgets/etichetta_scadenza.dart';
import '../widgets/larghezza_massima.dart';

/// La pagina di una singola confezione.
/// Riceve solo l'id (dall'indirizzo) e cerca la confezione nell'armadietto:
/// così funziona anche se la pagina viene aperta direttamente dall'URL.
class DettaglioScreen extends ConsumerWidget {
  final String id;

  const DettaglioScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final confezione =
        ref.watch(armadiettoProvider).where((c) => c.id == id).firstOrNull;
    final giorniPreavviso = ref.watch(giorniPreavvisoProvider);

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
      appBar: AppBar(
        actions: [_Menu(confezione: confezione)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LarghezzaMassima(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _Intestazione(confezione: confezione),
                _SchedaScadenza(
                  confezione: confezione,
                  giorniPreavviso: giorniPreavviso,
                ),
              _SchedaInformazioni(confezione: confezione),
              _Azioni(confezione: confezione),
              if (confezione.farmaco != null) const _NotaFoglio(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Il menu ⋮ in alto a destra: Modifica (in arrivo) ed Elimina.
class _Menu extends ConsumerWidget {
  final Confezione confezione;

  const _Menu({required this.confezione});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      onSelected: (scelta) async {
        if (scelta == 'modifica') {
          context.go('/confezione/${confezione.id}/modifica');
          return;
        }

        // Chiede conferma: un'eliminazione non si annulla
        final conferma = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('Eliminare ${confezione.nome}?'),
            content: const Text('La confezione verrà tolta dall\'armadietto.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Annulla'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Elimina'),
              ),
            ],
          ),
        );

        if (conferma != true || !context.mounted) return;
        final armadietto = ref.read(armadiettoProvider.notifier);
        context.go('/'); // prima si torna all'elenco...
        armadietto.elimina(confezione.id); // ...poi si elimina
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'modifica',
          child: Text('Modifica'),
        ),
        PopupMenuItem(value: 'elimina', child: Text('Elimina')),
      ],
    );
  }
}

/// I pulsanti in fondo, diversi a seconda della confezione.
class _Azioni extends ConsumerWidget {
  final Confezione confezione;

  const _Azioni({required this.confezione});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colori = Theme.of(context).colorScheme;

    // Scaduta: niente da usare o aprire, solo l'avviso e lo smaltimento
    if (giorniRimanenti(confezione) < 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Card(
            color: colori.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: colori.onErrorContainer),
                  Expanded(
                    child: Text(
                      'Questo farmaco è scaduto: non usarlo. Portalo nei '
                      'contenitori per i farmaci scaduti, che trovi in farmacia.',
                      style: TextStyle(color: colori.onErrorContainer),
                    ),
                  ),
                  if (confezione.farmaco != null)
                    _PulsanteFoglio(indirizzo: confezione.farmaco!.foglioIllustrativo),
                ],
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: () {
              ref.read(armadiettoProvider.notifier).segnaFinita(confezione.id);
              context.go('/');
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Segna come smaltito'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (confezione.contabile)
          FilledButton.icon(
            onPressed: () {
              // Era l'ultima unità dell'ultima scatola? Allora la confezione finisce
              final ultima =
                  confezione.quantita == 1 && confezione.unitaRimaste == 1;
              ref.read(armadiettoProvider.notifier).segnaUso(confezione.id);
              if (ultima) context.go('/');
            },
            icon: const Icon(Icons.remove_circle_outline),
            label: const Text('Segna uso'),
          )
        else if (!confezione.aperta)
          FilledButton.icon(
            onPressed: () async {
              final giorni = await showDialog<int>(
                context: context,
                builder: (_) => const _DialogoApertura(),
              );
              if (giorni == null) return; // l'utente ha annullato
              ref.read(armadiettoProvider.notifier).segnaAperta(
                    confezione.id,
                    data: DateTime.now(),
                    giorni: giorni,
                  );
            },
            icon: const Icon(Icons.lock_open),
            label: Text(confezione.quantita > 1
                ? 'Apri una scatola'
                : 'Segna come aperta'),
          ),
        OutlinedButton.icon(
          onPressed: () {
            ref.read(armadiettoProvider.notifier).segnaFinita(confezione.id);
            context.go('/');
          },
          icon: const Icon(Icons.check),
          label: const Text('Segna come finita'),
        ),
        if (confezione.farmaco != null)
          _PulsanteFoglio(indirizzo: confezione.farmaco!.foglioIllustrativo),
      ],
    );
  }
}

/// Chiede per quanti giorni si può usare il farmaco dopo l'apertura.
/// È Stateful: il testo scritto nel campo è stato effimero, di questo widget.
class _DialogoApertura extends StatefulWidget {
  const _DialogoApertura();

  @override
  State<_DialogoApertura> createState() => _DialogoAperturaState();
}

class _DialogoAperturaState extends State<_DialogoApertura> {
  final _controller = TextEditingController(text: '28');

  @override
  void dispose() {
    _controller.dispose(); // libera il controller quando il dialogo si chiude
    super.dispose();
  }

  /// Il numero scritto, se valido (intero maggiore di 0); altrimenti null.
  int? get _giorni {
    final numero = int.tryParse(_controller.text);
    return (numero != null && numero > 0) ? numero : null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Segna come aperta'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Text('Per quanti giorni si può usare dopo l\'apertura? '
              'Lo trovi sul foglio illustrativo.'),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Validità dopo l\'apertura',
              suffixText: 'giorni',
            ),
            onChanged: (_) => setState(() {}), // ricalcola se il numero è valido
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annulla'),
        ),
        FilledButton(
          // Disattivato (null) se il numero non è valido
          onPressed: _giorni == null ? null : () => Navigator.pop(context, _giorni),
          child: const Text('Conferma'),
        ),
      ],
    );
  }
}

/// Nome, descrizione della confezione e principio attivo.
class _Intestazione extends StatelessWidget {
  final Confezione confezione;

  const _Intestazione({required this.confezione});

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final farmaco = confezione.farmaco;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(confezione.nome, style: testi.headlineSmall),
        Text(farmaco?.confezione ?? 'Inserito a mano', style: testi.bodyMedium),
        if (farmaco != null) Text(farmaco.principioAttivo, style: testi.bodySmall),
      ],
    );
  }
}

/// La scheda principale: quando scade davvero, e da quando è aperta.
class _SchedaScadenza extends StatelessWidget {
  final Confezione confezione;
  final int giorniPreavviso;

  const _SchedaScadenza({
    required this.confezione,
    required this.giorniPreavviso,
  });

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final scaduta = giorniRimanenti(confezione) < 0;
    final apertura = confezione.dataApertura; // locale: type promotion
    final giorni = confezione.giorniDopoApertura;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              '${scaduta ? 'Scaduto il' : 'Scade il'} '
              '${dataEstesa(scadenzaEffettiva(confezione))}',
              style: testi.titleMedium,
            ),
            EtichettaScadenza(
              confezione: confezione,
              giorniPreavviso: giorniPreavviso,
            ),
            if (apertura != null)
              Text(
                'Aperta il ${dataEstesa(apertura)}'
                '${giorni != null ? ' · valida $giorni giorni' : ''}',
                style: testi.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

/// Le altre informazioni, una per riga.
class _SchedaInformazioni extends StatelessWidget {
  final Confezione confezione;

  const _SchedaInformazioni({required this.confezione});

  @override
  Widget build(BuildContext context) {
    final farmaco = confezione.farmaco;

    return Card(
      child: Column(
        children: [
          _Info(
            icona: Icons.event_outlined,
            etichetta: 'Scadenza sulla scatola',
            valore: dataBreve(confezione.scadenza),
          ),
          _Info(
            icona: Icons.inventory_2_outlined,
            etichetta: 'Confezioni',
            valore: '${confezione.quantita}',
          ),
          if (confezione.contabile)
            _Info(
              icona: Icons.medication_outlined,
              etichetta: 'Nella scatola in uso',
              valore: descrizioneUnita(confezione),
            ),
          if (farmaco != null)
            _Info(
              icona: Icons.category_outlined,
              etichetta: 'Forma',
              valore: farmaco.forma,
            ),
        ],
      ),
    );
  }
}

/// Una riga di informazione: icona, valore in evidenza, etichetta sotto.
class _Info extends StatelessWidget {
  final IconData icona;
  final String etichetta;
  final String valore;

  const _Info({
    required this.icona,
    required this.etichetta,
    required this.valore,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icona),
        title: Text(valore),
        subtitle: Text(etichetta),
      );

}


/// Apre il foglio illustrativo AIFA (un PDF) nel browser o nel lettore di PDF.
class _PulsanteFoglio extends StatelessWidget {
  final String indirizzo;

  const _PulsanteFoglio({required this.indirizzo});

  Future<void> _apri(BuildContext context) async {
    final aperto = await launchUrl(
      Uri.parse(indirizzo),
      mode: LaunchMode.externalApplication, // fuori dall'app: browser o lettore PDF
    );
    if (aperto || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Non riesco ad aprire il foglio illustrativo')),
    );
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: () => _apri(context),
        icon: const Icon(Icons.download_outlined),
        label: const Text('Scarica il foglio illustrativo (PDF)'),
      );
}

/// Nota informativa sul foglio illustrativo, sotto i pulsanti.
class _NotaFoglio extends StatelessWidget {
  const _NotaFoglio();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colore = tema.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Icon(Icons.info_outline, size: 18, color: colore),
        Expanded(
          child: Text(
            'Il foglio illustrativo viene dal sito AIFA: per alcuni farmaci '
            'potrebbe non essere disponibile. In quel caso fai riferimento '
            'al foglio nella confezione.',
            style: tema.textTheme.bodySmall?.copyWith(color: colore),
          ),
        ),
      ],
    );
  }
}