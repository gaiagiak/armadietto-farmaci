import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Giorni di preavviso per lo stato "in scadenza".
/// Per ora un valore fisso; con la schermata Impostazioni diventerà
/// modificabile dall'utente e salvato sul dispositivo.
final giorniPreavvisoProvider = Provider<int>((ref) => 30);
