import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/farmaco.dart';
import '../../models/catalogo.dart';
import '../../state/catalogo_provider.dart';
import '../formati.dart';
import '../tema.dart';
import '../widgets/larghezza_massima.dart';

/// La ricerca nel catalogo AIFA: si scrive, i risultati si aggiornano,
/// e toccando un farmaco si apre il modulo Aggiungi già compilato.
class CercaScreen extends ConsumerStatefulWidget {
  const CercaScreen({super.key});

  @override
  ConsumerState<CercaScreen> createState() => _CercaScreenState();
}

class _CercaScreenState extends ConsumerState<CercaScreen> {
  final _testo = TextEditingController(); // stato effimero: cosa sto cercando

  @override
  void dispose() {
    _testo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = ref.watch(catalogoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cerca un farmaco')),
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
        data: (catalogo) => _ricerca(catalogo),
      ),
    );
  }

  /// Il campo di ricerca, i risultati e la nota sulla fonte dei dati.
  Widget _ricerca(Catalogo catalogo) {
    final risultati = catalogo.cerca(_testo.text);

    return LarghezzaMassima(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _testo,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Nome o principio attivo',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _testo.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Cancella',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_testo.clear),
                      ),
              ),
              onChanged: (_) => setState(() {}), // ricalcola i risultati
            ),
          ),
          Expanded(child: _elenco(risultati)),
          // La licenza CC-BY chiede di citare la fonte dei dati
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Dati ${catalogo.fonte} · licenza ${catalogo.licenza} · '
              'aggiornati al ${dataEstesa(DateTime.parse(catalogo.aggiornato))}',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _elenco(List<Farmaco> risultati) {
    if (_testo.text.trim().length < 2) {
      return const Center(child: Text('Scrivi almeno 2 lettere'));
    }
    if (risultati.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            const Text('Nessun farmaco trovato.'),
            OutlinedButton(
              onPressed: () => context.go('/aggiungi'),
              child: const Text('Aggiungilo a mano'),
            ),
          ],
        ),
      );
    }
    // .builder costruisce solo le righe visibili: va bene anche con migliaia
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: risultati.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _RigaFarmaco(farmaco: risultati[i]),
      ),
    );
  }
}

/// Un risultato della ricerca, con lo stesso aspetto delle card della home.
class _RigaFarmaco extends StatelessWidget {
  final Farmaco farmaco;

  const _RigaFarmaco({required this.farmaco});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colori = tema.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/aggiungi?aic=${farmaco.aic}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colori.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  iconaPerForma(farmaco.forma),
                  color: colori.onPrimaryContainer,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(farmaco.nome, style: tema.textTheme.titleMedium),
                    Text(
                      farmaco.confezione,
                      style: tema.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      farmaco.principioAttivo,
                      style: tema.textTheme.labelSmall?.copyWith(
                        color: colori.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.add_circle, color: colori.primary),
            ],
          ),
        ),
      ),
    );
  }
}
