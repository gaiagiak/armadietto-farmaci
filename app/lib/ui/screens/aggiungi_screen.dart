import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/confezione.dart';
import '../../models/operazioni.dart';
import '../../state/armadietto_provider.dart';
import '../formati.dart';

/// Il modulo di una confezione: vuoto per aggiungerne una nuova,
/// già compilato per modificarne una esistente (se riceve un id).
class AggiungiScreen extends ConsumerStatefulWidget {
  final String? id; // null = nuova confezione

  const AggiungiScreen({super.key, this.id});

  @override
  ConsumerState<AggiungiScreen> createState() => _AggiungiScreenState();
}

class _AggiungiScreenState extends ConsumerState<AggiungiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _unita = TextEditingController();

  Confezione? _originale; // la confezione da modificare (null = nuova)
  DateTime? _scadenza;
  bool _erroreScadenza = false;
  int _quantita = 1;
  bool _contabile = false;

  /// Eseguito una volta, quando il modulo viene creato:
  /// se c'è un id, riempie i campi con i dati della confezione.
  @override
  void initState() {
    super.initState();
    final id = widget.id;
    if (id == null) return;

    final c = ref.read(armadiettoProvider).where((c) => c.id == id).firstOrNull;
    if (c == null) return;
    _originale = c;
    _nome.text = c.nome;
    _scadenza = c.scadenza;
    _quantita = c.quantita;
    _contabile = c.contabile;
    final totali = c.unitaTotali;
    if (totali != null) _unita.text = '$totali';
  }

  @override
  void dispose() {
    _nome.dispose();
    _unita.dispose();
    super.dispose();
  }

  Future<void> _scegliScadenza() async {
    final oggi = DateTime.now();
    final scelta = await showDatePicker(
      context: context,
      initialDate: _scadenza ?? DateTime(oggi.year + 1, oggi.month, oggi.day),
      firstDate: DateTime(oggi.year - 5),
      lastDate: DateTime(oggi.year + 15),
      helpText: 'Scadenza sulla scatola',
    );
    if (scelta == null) return;
    setState(() {
      _scadenza = scelta;
      _erroreScadenza = false;
    });
  }

  void _salva() {
    final scadenza = _scadenza;
    final campiValidi = _formKey.currentState!.validate();
    setState(() => _erroreScadenza = scadenza == null);
    if (!campiValidi || scadenza == null) return;

    final unita = _contabile ? int.parse(_unita.text) : null;
    final armadietto = ref.read(armadiettoProvider.notifier);
    final originale = _originale;

    if (originale == null) {
      // Nuova confezione
      armadietto.aggiungi(
        Confezione(
          id: Confezione.nuovoId(),
          nomeLibero: _nome.text.trim(),
          scadenza: scadenza,
          quantita: _quantita,
          unitaTotali: unita,
          unitaRimaste: unita,
        ),
      );
      context.go('/');
    } else {
      // Modifica di una confezione esistente
      armadietto.aggiorna(
        applicaModifiche(
          originale,
          nome: _nome.text.trim(),
          scadenza: scadenza,
          quantita: _quantita,
          unitaTotali: unita,
        ),
      );
      context.go('/confezione/${originale.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Indirizzo di modifica con un id che non esiste
    if (widget.id != null && _originale == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifica')),
        body: const Center(
          child: Text('Questa confezione non è nell\'armadietto.'),
        ),
      );
    }

    final modifica = _originale != null;
    final daCatalogo = _originale?.farmaco != null;
    final scadenza = _scadenza;

    return Scaffold(
      appBar: AppBar(
        title: Text(modifica ? 'Modifica confezione' : 'Aggiungi all\'armadietto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              enabled: !daCatalogo, // il nome del catalogo non si cambia
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nome del farmaco',
                hintText: 'Es. Tachipirina 500 mg',
              ),
              validator: (testo) => (testo == null || testo.trim().isEmpty)
                  ? 'Scrivi il nome del farmaco'
                  : null,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _scegliScadenza,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Scadenza sulla scatola',
                  prefixIcon: const Icon(Icons.event_outlined),
                  errorText:
                      _erroreScadenza ? 'Scegli la data di scadenza' : null,
                ),
                child: Text(
                  scadenza == null ? 'Tocca per scegliere' : dataBreve(scadenza),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text('Confezioni uguali')),
                IconButton.outlined(
                  onPressed:
                      _quantita > 1 ? () => setState(() => _quantita--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '$_quantita',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton.filled(
                  onPressed:
                      _quantita < 99 ? () => setState(() => _quantita++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Si contano (compresse, bustine…)'),
              subtitle: const Text('Potrai segnare ogni uso'),
              value: _contabile,
              onChanged: (valore) => setState(() => _contabile = valore),
            ),
            if (_contabile)
              TextFormField(
                controller: _unita,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quante in ogni scatola',
                  suffixText: 'unità',
                ),
                validator: (testo) {
                  final numero = int.tryParse(testo ?? '');
                  return (numero == null || numero <= 0)
                      ? 'Scrivi un numero maggiore di 0'
                      : null;
                },
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _salva,
              icon: Icon(modifica ? Icons.check : Icons.add),
              label: Text(modifica ? 'Salva modifiche' : 'Aggiungi all\'armadietto'),
            ),
          ],
        ),
      ),
    );
  }
}