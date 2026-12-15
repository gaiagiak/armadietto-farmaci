import 'package:material_ui/material_ui.dart';

import '../models/scadenza.dart';

/// Il colore da cui Material 3 genera tutta la palette dell'app.
const _coloreBase = Color(0xFF2E7D6B); // verde "farmacia"

ThemeData temaChiaro() => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: _coloreBase),
      useMaterial3: true,
    );

ThemeData temaScuro() => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _coloreBase,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );

/// Coppia di colori per l'etichetta della scadenza: sfondo e testo.
class ColoriScadenza {
  final Color sfondo;
  final Color testo;
  const ColoriScadenza(this.sfondo, this.testo);
}

/// Colori dell'etichetta in base allo stato, con varianti per il tema scuro.
ColoriScadenza coloriScadenza(StatoScadenza stato, Brightness luminosita) {
  final scuro = luminosita == Brightness.dark;
  switch (stato) {
    case StatoScadenza.scaduto:
      return scuro
          ? const ColoriScadenza(Color(0xFF8C1D18), Color(0xFFFFDAD6))
          : const ColoriScadenza(Color(0xFFFFDAD6), Color(0xFF8C1D18));
    case StatoScadenza.inScadenza:
      return scuro
          ? const ColoriScadenza(Color(0xFF7A4100), Color(0xFFFFE0B2))
          : const ColoriScadenza(Color(0xFFFFE0B2), Color(0xFF7A4100));
    case StatoScadenza.ok:
      return scuro
          ? const ColoriScadenza(Color(0xFF1B5E20), Color(0xFFC8E6C9))
          : const ColoriScadenza(Color(0xFFC8E6C9), Color(0xFF1B5E20));
  }
}

/// Un'icona diversa per ogni stato: così lo stato si capisce
/// anche senza distinguere i colori (accessibilità).
IconData iconaScadenza(StatoScadenza stato) {
  switch (stato) {
    case StatoScadenza.scaduto:
      return Icons.error_outline;
    case StatoScadenza.inScadenza:
      return Icons.schedule;
    case StatoScadenza.ok:
      return Icons.check_circle_outline;
  }
}
