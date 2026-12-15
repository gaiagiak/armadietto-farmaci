import 'package:material_ui/material_ui.dart';

import '../../models/confezione.dart';
import 'etichetta_scadenza.dart';

/// Una riga dell'elenco dell'armadietto.
/// Stateless: riceve i dati dal genitore (come @Input) e avvisa
/// il genitore quando viene toccata con onTap (come @Output).
class RigaConfezione extends StatelessWidget {
  final Confezione confezione;
  final int giorniPreavviso;
  final VoidCallback? onTap;

  const RigaConfezione({
    super.key,
    required this.confezione,
    required this.giorniPreavviso,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final descrizione = confezione.farmaco?.confezione ?? 'Inserito a mano';

    return InkWell(
      onTap: onTap, // l'effetto "onda" al tocco e la chiamata al genitore
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 8, // spazio tra i testi e il lucchetto
          children: [
            // Colonna con nome, descrizione ed etichetta: prende tutto lo spazio libero
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6, // stesso spazio tra nome, descrizione ed etichetta
                children: [
                  Text(
                    confezione.quantita > 1
                        ? '${confezione.nome} ×${confezione.quantita}'
                        : confezione.nome,
                    style: testi.titleMedium,
                  ),
                  Text(
                    descrizione,
                    style: testi.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis, // "…" se il testo è troppo lungo
                  ),
                  EtichettaScadenza(
                    confezione: confezione,
                    giorniPreavviso: giorniPreavviso,
                  ),
                ],
              ),
            ),
            // A destra: un lucchetto aperto se la confezione è stata aperta
            if (confezione.aperta)
              const Tooltip(
                message: 'Confezione aperta',
                child: Icon(Icons.lock_open),
              ),
          ],
        ),
      ),
    );
  }
}
