import 'package:material_ui/material_ui.dart';

import '../../models/confezione.dart';
import '../../models/scadenza.dart';
import '../tema.dart';

/// Il "bollino" colorato con lo stato della scadenza, es. "Scade tra 5 giorni".
/// Stateless: riceve la confezione dal genitore e la disegna.
class EtichettaScadenza extends StatelessWidget {
  final Confezione confezione;
  final int giorniPreavviso;

  const EtichettaScadenza({
    super.key,
    required this.confezione,
    required this.giorniPreavviso,
  });

  @override
  Widget build(BuildContext context) {
    final giorni = giorniRimanenti(confezione);
    final stato =
        statoScadenza(confezione, giorniPreavviso: giorniPreavviso);
    final colori = coloriScadenza(stato, Theme.of(context).brightness);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colori.sfondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // largo quanto il contenuto, non tutta la riga
        spacing: 4, // spazio tra icona e testo, come "gap" in CSS
        children: [
          Icon(iconaScadenza(stato), size: 16, color: colori.testo),
          Text(
            descrizioneScadenza(giorni),
            style: TextStyle(
              color: colori.testo,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
