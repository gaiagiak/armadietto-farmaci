import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'state/impostazioni_provider.dart';
import 'ui/tema.dart';

/// Il widget radice: configura l'app (titolo, temi, lingua) e la navigazione.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Armadietto dei farmaci',
      debugShowCheckedModeBanner: false,
      theme: temaChiaro(),
      darkTheme: temaScuro(),
      themeMode: ref.watch(temaProvider), // scelto nelle Impostazioni
      routerConfig: router,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('it')],
      locale: const Locale('it'),
    );
  }
}