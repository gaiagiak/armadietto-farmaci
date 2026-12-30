import 'package:material_ui/material_ui.dart';

import '../models/scadenza.dart';
import '../models/confezione.dart';

// Palette dello Stile 5 ("ibrido chiaro"), presa dalla bozza scelta.
const _primario = Color(0xFF0E6B63); // verde petrolio: pulsanti, pulsante Aggiungi
const _sfondo = Color(0xFFFBF7F0); // crema caldo
const _testo = Color(0xFF15201E);
const _intestazione = Color(0xFFDCEFE9); // menta chiaro
const _intestazioneScura = Color(0xFF1E3A35); // la stessa menta, per il tema scuro

/// Il colore dell'intestazione (menta), con la sua versione scura.
Color coloreIntestazione(Brightness luminosita) =>
    luminosita == Brightness.dark ? _intestazioneScura : _intestazione;

ThemeData temaChiaro() => _tema(Brightness.light);
ThemeData temaScuro() => _tema(Brightness.dark);

/// Un solo punto per costruire entrambi i temi: cambia solo la luminosità.
ThemeData _tema(Brightness luminosita) {
  final scuro = luminosita == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: _primario, brightness: luminosita);
  // Nel tema chiaro usiamo esattamente i colori della bozza
  final colori = scuro
      ? base
      : base.copyWith(primary: _primario, surface: _sfondo, onSurface: _testo);
  final coloreCard = scuro ? colori.surfaceContainerHigh : Colors.white;
  final angoli16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

  return ThemeData(
    useMaterial3: true,
    colorScheme: colori,
    scaffoldBackgroundColor: colori.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: coloreIntestazione(luminosita),
      foregroundColor: colori.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0, // la barra non cambia colore quando si scorre
    ),
    cardTheme: CardThemeData(
      color: coloreCard,
      elevation: scuro ? 0 : 1, // ombra leggera solo nel tema chiaro
      shadowColor: const Color(0x333C2D14), // ombra calda, come nella bozza
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colori.primary,
      foregroundColor: colori.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 48), shape: angoli16),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48), shape: angoli16),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: coloreCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Coppia di colori per l'etichetta della scadenza: sfondo e testo.
class ColoriScadenza {
  final Color sfondo;
  final Color testo;
  const ColoriScadenza(this.sfondo, this.testo);
}

/// Colori dei bollini, presi dalla bozza; nel tema scuro, versioni più cupe.
ColoriScadenza coloriScadenza(StatoScadenza stato, Brightness luminosita) {
  final scuro = luminosita == Brightness.dark;
  switch (stato) {
    case StatoScadenza.scaduto:
      return scuro
          ? const ColoriScadenza(Color(0xFF8C1D18), Color(0xFFFFDAD6))
          : const ColoriScadenza(Color(0xFFFBE9E7), Color(0xFF9B1C13));
    case StatoScadenza.inScadenza:
      return scuro
          ? const ColoriScadenza(Color(0xFF7A4100), Color(0xFFFFE0B2))
          : const ColoriScadenza(Color(0xFFFDF0DC), Color(0xFF8A4B00));
    case StatoScadenza.ok:
      return scuro
          ? const ColoriScadenza(Color(0xFF1B5E20), Color(0xFFC8E6C9))
          : const ColoriScadenza(Color(0xFFE3F3E7), Color(0xFF1E6B3A));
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

/// Un'icona che richiama la forma del farmaco, come nella bozza.
IconData iconaForma(Confezione c) => iconaPerForma(c.farmaco?.forma ?? '');

/// La stessa icona, partendo dal testo della forma (es. "Collirio, soluzione").
IconData iconaPerForma(String forma) {
  final f = forma.toLowerCase();
  if (f.contains('collir') || f.contains('gocce')) {
    return Icons.water_drop_outlined;
  }
  if (f.contains('sciroppo') ||
      f.contains('sospensione') ||
      f.contains('soluzione')) {
    return Icons.local_drink_outlined;
  }
  if (f.contains('crema') ||
      f.contains('gel') ||
      f.contains('pomata') ||
      f.contains('unguento')) {
    return Icons.sanitizer_outlined;
  }
  return Icons.medication_outlined; // compresse, bustine, inseriti a mano
}