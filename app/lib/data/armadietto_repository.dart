import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';

import '../models/confezione.dart';
import 'nomi_box.dart';

/// L'unico punto dell'app che sa che le confezioni sono salvate in Hive.
/// Il resto dell'app (Notifier, schermate) parla solo con lui.
class ArmadiettoRepository {
  ///Il box è già stato aperto nel main
  Box get _box => Hive.box(boxArmadietto);

  /// Tutte le confezioni salvate, ritrasformate in oggetti.
  List<Confezione> carica() => [
    for ( final valore in _box.values)
    Confezione.fromJson(Map<String, dynamic>.from(valore as Map)),
  ];

  /// Salva una confezione e se già esistente, viene sovrascritta
  void salva(Confezione confezione) => _box.put(confezione.id, confezione.toJson());

  /// Cancella la confezione con l'id
  void elimina (String id) => _box.delete(id);
}

/// Rende il repository disponibile all'app
final armadiettoRepositoryProvider = 
Provider<ArmadiettoRepository>((ref) => ArmadiettoRepository());