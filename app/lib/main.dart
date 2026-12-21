import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'app.dart';
import 'data/nomi_box.dart';

/// Punto di partenza dell'app.
/// Prima di mostrare qualsiasi cosa, prepara Hive e apre i box:
/// è l'unica operazione lenta, e la facciamo una volta sola.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox(boxArmadietto);
  await Hive.openBox(boxCatalogo);
  await Hive.openBox(boxImpostazioni);

  runApp(const ProviderScope(child: App()));
}
