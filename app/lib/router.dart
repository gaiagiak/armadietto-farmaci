import 'package:go_router/go_router.dart';
import 'ui/screens/aggiungi_screen.dart';
import 'ui/screens/armadietto_screen.dart';
import 'ui/screens/dettaglio_screen.dart';

/// La mappa delle pagine dell'app: ogni indirizzo corrisponde a una schermata.
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ArmadiettoScreen(),
      routes: [
        // Sotto-pagina di "/": l'indirizzo completo è /confezione/<id>
        GoRoute(
          path: 'aggiungi',
          builder: (context, state) => const AggiungiScreen(),
        ),        
        GoRoute(
          path: 'confezione/:id',
          builder: (context, state) =>
              DettaglioScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);