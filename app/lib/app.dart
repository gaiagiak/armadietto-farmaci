
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'ui/tema.dart';

/// Il widget radice: configura l'app (titolo, temi) e la navigazione.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Armadietto dei farmaci',
      debugShowCheckedModeBanner: false,
      theme: temaChiaro(),
      darkTheme: temaScuro(),
      themeMode: ThemeMode.system,
      routerConfig: router, // la mappa delle pagine
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('it')],
      locale: const Locale('it'),
    );
  }
}