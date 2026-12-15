import 'package:flutter/material.dart';

import 'ui/screens/armadietto_screen.dart';
import 'ui/tema.dart';

/// Il widget radice: configura l'app (titolo, temi) e sceglie la prima schermata.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Armadietto dei farmaci',
      debugShowCheckedModeBanner: false, // toglie la scritta "DEBUG" in alto
      theme: temaChiaro(),
      darkTheme: temaScuro(),
      themeMode: ThemeMode.system, // per ora segue il telefono; poi lo sceglierà l'utente
      home: const ArmadiettoScreen(),
    );
  }
}
