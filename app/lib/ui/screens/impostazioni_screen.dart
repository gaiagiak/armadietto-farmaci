import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/impostazioni_repository.dart';
import '../../state/catalogo_provider.dart';
import '../../state/impostazioni_provider.dart';
import '../formati.dart';
import '../widgets/larghezza_massima.dart';

/// Le impostazioni: preavviso delle scadenze, tema, elenco farmaci AIFA.
class ImpostazioniScreen extends ConsumerWidget {
  const ImpostazioniScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final giorni = ref.watch(giorniPreavvisoProvider);
    final tema = ref.watch(temaProvider);
    final testi = Theme.of(context).textTheme;
    const predefiniti = ImpostazioniRepository.giorniPreavvisoPredefiniti;

    return Scaffold(
      appBar: AppBar(title: const Text('Impostazioni')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: LarghezzaMassima(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Avvisi ---
              Text('Avvisi', style: testi.titleSmall),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Segnala come "in scadenza"'),
                          ),
                          Text('$giorni giorni prima', style: testi.titleSmall),
                        ],
                      ),
                      Slider(
                        value: giorni.toDouble(),
                        min: 7,
                        max: 90,
                        divisions: 83, // un passo per ogni giorno, da 7 a 90
                        label: '$giorni giorni',
                        onChanged: (valore) => ref
                            .read(giorniPreavvisoProvider.notifier)
                            .cambia(valore.round()),
                      ),
                      TextButton(
                        onPressed: giorni == predefiniti
                            ? null
                            : () => ref
                                  .read(giorniPreavvisoProvider.notifier)
                                  .cambia(predefiniti),
                        child: const Text('Ripristina 30 giorni'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- Aspetto ---
              Text('Aspetto', style: testi.titleSmall),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Sistema'),
                        icon: Icon(Icons.brightness_auto),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Chiaro'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Scuro'),
                        icon: Icon(Icons.dark_mode),
                      ),
                    ],
                    selected: {tema},
                    onSelectionChanged: (scelta) =>
                        ref.read(temaProvider.notifier).cambia(scelta.first),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- Dati ---
              Text('Dati', style: testi.titleSmall),
              const SizedBox(height: 8),
              const _SchedaCatalogo(),
              const SizedBox(height: 16),
              Text(
                'Fonte: AIFA, open data, licenza CC-BY 4.0. L\'app registra ciò '
                'che inserisci e non dà consigli medici.',
                style: testi.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lo stato dell'elenco AIFA e il pulsante per aggiornarlo.
/// Stateful: "aggiornamento in corso" è stato effimero di questa scheda.
class _SchedaCatalogo extends ConsumerStatefulWidget {
  const _SchedaCatalogo();

  @override
  ConsumerState<_SchedaCatalogo> createState() => _SchedaCatalogoState();
}

class _SchedaCatalogoState extends ConsumerState<_SchedaCatalogo> {
  bool _inCorso = false;

  Future<void> _aggiorna() async {
    setState(() => _inCorso = true);
    final riuscito = await ref.read(catalogoProvider.notifier).aggiorna();
    if (!mounted) return; // la pagina potrebbe essere stata chiusa
    setState(() => _inCorso = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          riuscito
              ? 'Elenco aggiornato'
              : 'Aggiornamento non riuscito: controlla la connessione',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = ref.watch(catalogoProvider);

    return Card(
      child: ListTile(
        leading: const Icon(Icons.inventory_2_outlined),
        title: const Text('Elenco farmaci AIFA'),
        subtitle: catalogo.when(
          data: (c) => Text(
            '${c.farmaci.length} confezioni · dati del '
            '${dataEstesa(DateTime.parse(c.aggiornato))}',
          ),
          loading: () => const Text('Scaricamento in corso…'),
          error: (errore, _) =>
              const Text('Non scaricato: serve la connessione'),
        ),
        trailing: _inCorso
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                tooltip: 'Aggiorna l\'elenco',
                icon: const Icon(Icons.refresh),
                onPressed: _aggiorna,
              ),
      ),
    );
  }
}
