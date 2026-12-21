import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/confezione.dart';
import '../../state/armadietto_provider.dart';
import '../formati.dart';

/// Il modulo per aggiungere a mano una confezione all'armadietto.
/// È un ConsumerStatefulWidget: ha uno stato suo (i campi del modulo,
/// stato effimero) e usa anche Riverpod (per salvare nell'armadietto).
class AggiungiScreen extends ConsumerStatefulWidget {
  const AggiungiScreen({super.key});

  @override
  ConsumerState<AggiungiScreen> createState() => _AggiungiScreenState();
}

class _AggiungiScreenState extends ConsumerState<AggiungiScreen> {
  final _formKey = GlobalKey<FormState>(); // per validare tutti i campi insieme
  final _nome = TextEditingController();
  final _unita = TextEditingController();

  DateTime? _scadenza; // null finché l'utente non la sceglie
  bool _erroreScadenza = false;
  int _quantita = 1;
  bool _contabile = false;

  @override
  void dispose() {
    _nome.dispose();
    _unita.dispose();
    super.dispose();
  }

  /// Apre il calendario e, se l'utente sceglie una data, la salva nello stato.
  Future<void> _scegliScadenza() async {
    final oggi = DateTime.now();
    final scelta = await showDatePicker(
      context: context,
      initialDate: _scadenza ?? DateTime(oggi.year + 1, oggi.month, oggi.day),
      firstDate: DateTime(oggi.year - 5),
      lastDate: DateTime(oggi.year + 15),
      helpText: 'Scadenza sulla scatola',
    );
    if (scelta == null) return; // annullato
    setState(() {
      _scadenza = scelta;
      _erroreScadenza = false;
    });
  }

  /// Controlla i campi e, se è tutto a posto, aggiunge la confezione.
  void _salva() {
    final scadenza = _scadenza; // locale: type promotion
    final campiValidi = _formKey.currentState!.validate();
    setState(() => _erroreScadenza = scadenza == null);
    if (!campiValidi || scadenza == null) return;

    final unita = _contabile ? int.parse(_unita.text) : null;
    ref.read(armadiettoProvider.notifier).aggiungi(
          Confezione(
            id: Confezione.nuovoId(),
            nomeLibero: _nome.text.trim(),
            scadenza: scadenza,
            quantita: _quantita,
            unitaTotali: unita,
            unitaRimaste: unita, // all'inizio la scatola è piena
          ),
        );
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final scadenza = _scadenza;

    return Scaffold(
      appBar: AppBar(title: const Text('Aggiungi all\'armadietto')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nome
            TextFormField(
              controller: _nome,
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

            // Scadenza: si tocca e si apre il calendario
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

            // Quantità: pulsanti − e +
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

            // Si contano? Se sì, compare il campo delle unità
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
              icon: const Icon(Icons.add),
              label: const Text('Aggiungi all\'armadietto'),
            ),
          ],
        ),
      ),
    );
  }
}