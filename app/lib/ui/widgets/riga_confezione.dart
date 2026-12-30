import 'package:material_ui/material_ui.dart';

import '../../models/confezione.dart';
import '../../models/operazioni.dart';
import '../../models/scadenza.dart';
import '../tema.dart';
import 'etichetta_scadenza.dart';

/// Una riga dell'elenco, come card: icona colorata, nome, descrizione,
/// bollino della scadenza e, se aperta, il lucchetto.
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
    final tema = Theme.of(context);
    final stato = statoScadenza(confezione, giorniPreavviso: giorniPreavviso);
    final colori = coloriScadenza(stato, tema.brightness);
    final unita = descrizioneUnita(confezione);
    final descrizione = [
      confezione.farmaco?.confezione ?? 'Inserito a mano',
      if (unita.isNotEmpty) unita,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias, // l'"onda" del tocco resta dentro gli angoli
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              // Il riquadro con l'icona, del colore dello stato
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colori.sfondo,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(iconaForma(confezione), color: colori.testo),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      confezione.quantita > 1
                          ? '${confezione.nome} ×${confezione.quantita}'
                          : confezione.nome,
                      style: tema.textTheme.titleMedium,
                    ),
                    Text(
                      descrizione,
                      style: tema.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    EtichettaScadenza(
                      confezione: confezione,
                      giorniPreavviso: giorniPreavviso,
                    ),
                  ],
                ),
              ),
              if (confezione.aperta)
                Tooltip(
                  message: 'Confezione aperta',
                  child: Icon(
                    Icons.lock_open,
                    size: 18,
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}