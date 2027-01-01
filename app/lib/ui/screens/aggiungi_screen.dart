import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/catalogo.dart';
import '../../models/confezione.dart';
import '../../models/farmaco.dart';
import '../../models/operazioni.dart';
import '../../state/armadietto_provider.dart';
import '../../state/catalogo_provider.dart';
import '../formati.dart';
import '../widgets/larghezza_massima.dart';

/// Il modulo di una confezione. Tre modi di partire:
/// - vuoto (inserimento a mano);
/// - con un aic: farmaco scelto dal catalogo, dati già compilati;
/// - con un id: modifica di una confezione esistente.
class AggiungiScreen extends ConsumerStatefulWidget {
  final String? id; // confezione da modificare
  final String? aic; // farmaco scelto dal catalogo

  const AggiungiScreen({super.key, this.id, this.aic});

  @override
  ConsumerState<AggiungiScreen> createState() => _AggiungiScreenState();
}

class _AggiungiScreenState extends ConsumerState<AggiungiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _unita = TextEditingController();

  Confezione? _originale; // la confezione da modificare (null = nuova)
  Farmaco? _farmaco; // il farmaco del catalogo (null = inserito a mano)
  DateTime? _scadenza;
  bool _erroreScadenza = false;
  int _quantita = 1;
  bool _contabile = false;
  bool _giaAperta = false;
  DateTime _dataApertura = DateTime.now(); // di partenza: oggi
  final _giorniValidita = TextEditingController(text: '28');

  @override
  void initState() {
    super.initState();
    final id = widget.id;
    final aic = widget.aic;

    if (id != null) {
      // Modifica: riempie i campi con la confezione esistente
      final c = ref
          .read(armadiettoProvider)
          .where((c) => c.id == id)
          .firstOrNull;
      if (c == null) return;
      _originale = c;
      _farmaco = c.farmaco;
      _nome.text = c.nome;
      _scadenza = c.scadenza;
      _quantita = c.quantita;
      _contabile = c.contabile;
      final totali = c.unitaTotali;
      if (totali != null) _unita.text = '$totali';
    } else if (aic != null) {
      // Dal catalogo: cerca il farmaco con quel codice
      final catalogo = ref.read(catalogoProvider).value;
      final f = catalogo?.farmaci.where((f) => f.aic == aic).firstOrNull;
      if (f == null) return; // catalogo non pronto o codice sconosciuto: a mano
      _farmaco = f;
      _nome.text = f.nome;
      final unita = unitaDallaDescrizione(f.confezione);
      if (unita != null) {
        _contabile = true;
        _unita.text = '$unita';
      }
    }
  }

  @override
  void dispose() {
    _nome.dispose();
    _unita.dispose();
    _giorniValidita.dispose();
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

  Future<void> _scegliApertura() async {
    final oggi = DateTime.now();
    final scelta = await showDatePicker(
      context: context,
      initialDate: _dataApertura,
      firstDate: DateTime(oggi.year - 3),
      lastDate: oggi, // non si può aprire una confezione nel futuro
      helpText: 'Quando l\'hai aperta?',
    );
    if (scelta == null) return;
    setState(() => _dataApertura = scelta);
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
      final farmaco = _farmaco;
      final nuova = Confezione(
        id: Confezione.nuovoId(),
        farmaco: farmaco,
        nomeLibero: farmaco == null ? _nome.text.trim() : null,
        scadenza: scadenza,
        quantita: _quantita,
        unitaTotali: unita,
        unitaRimaste: unita,
      );
      armadietto.aggiungi(nuova);

      if (_giaAperta && !_contabile) {
        armadietto.segnaAperta(
          nuova.id,
          data: _dataApertura,
          giorni: int.parse(_giorniValidita.text),
        );
      }
      context.go('/');
    } else {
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
    if (widget.id != null && _originale == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifica')),
        body: const Center(
          child: Text('Questa confezione non è nell\'armadietto.'),
        ),
      );
    }

    final modifica = _originale != null;
    final farmaco = _farmaco;
    final scadenza = _scadenza;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          modifica ? 'Modifica confezione' : 'Aggiungi all\'armadietto',
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: LarghezzaMassima(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Se viene dal catalogo, i dati AIFA in una scheda
                if (farmaco != null) ...[
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.medication_outlined),
                      title: Text(farmaco.nome),
                      subtitle: Text(
                        '${farmaco.confezione}\n${farmaco.principioAttivo}',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else ...[
                  TextFormField(
                    controller: _nome,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nome del farmaco',
                      hintText: 'Es. Tachipirina 500 mg',
                    ),
                    validator: (testo) =>
                        (testo == null || testo.trim().isEmpty)
                        ? 'Scrivi il nome del farmaco'
                        : null,
                  ),
                  const SizedBox(height: 16),
                ],
                InkWell(
                  onTap: _scegliScadenza,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Scadenza sulla scatola',
                      prefixIcon: const Icon(Icons.event_outlined),
                      errorText: _erroreScadenza
                          ? 'Scegli la data di scadenza'
                          : null,
                    ),
                    child: Text(
                      scadenza == null
                          ? 'Tocca per scegliere'
                          : dataBreve(scadenza),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Text('Confezioni uguali')),
                    IconButton.outlined(
                      onPressed: _quantita > 1
                          ? () => setState(() => _quantita--)
                          : null,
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
                      onPressed: _quantita < 99
                          ? () => setState(() => _quantita++)
                          : null,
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
                // Già aperta: solo per una confezione nuova che non si conta
                if (!modifica && !_contabile) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('La confezione è già aperta'),
                    subtitle: const Text('Potrai segnarlo anche dopo'),
                    value: _giaAperta,
                    onChanged: (valore) => setState(() => _giaAperta = valore),
                  ),
                  if (_giaAperta) ...[
                    InkWell(
                      onTap: _scegliApertura,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Aperta il',
                          prefixIcon: Icon(Icons.lock_open),
                        ),
                        child: Text(dataBreve(_dataApertura)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _giorniValidita,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Validità dopo l\'apertura',
                        suffixText: 'giorni',
                        helperText: 'La trovi sul foglio illustrativo',
                      ),
                      validator: (testo) {
                        final numero = int.tryParse(testo ?? '');
                        return (numero == null || numero <= 0)
                            ? 'Scrivi un numero maggiore di 0'
                            : null;
                      },
                    ),
                  ],
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _salva,
                  icon: Icon(modifica ? Icons.check : Icons.add),
                  label: Text(
                    modifica ? 'Salva modifiche' : 'Aggiungi all\'armadietto',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
