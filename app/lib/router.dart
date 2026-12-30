import 'package:go_router/go_router.dart';

import 'ui/screens/aggiungi_screen.dart';
import 'ui/screens/armadietto_screen.dart';
import 'ui/screens/dettaglio_screen.dart';
import 'ui/screens/cerca_screen.dart';
import 'ui/screens/impostazioni_screen.dart';

/// La mappa delle pagine dell'app: ogni indirizzo corrisponde a una schermata.
final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ArmadiettoScreen(),
      routes: [
        // /aggiungi
        GoRoute(
          path: 'aggiungi',
                   builder: (context, state) =>
              AggiungiScreen(aic: state.uri.queryParameters['aic']),
        ),
         GoRoute(
          path: 'cerca',
          builder: (context, state) => const CercaScreen(),
        ),
        GoRoute(
          path: 'impostazioni',
          builder: (context, state) => const ImpostazioniScreen(),
        ),
        // /confezione/<id>
        GoRoute(
          path: 'confezione/:id',
          builder: (context, state) =>
              DettaglioScreen(id: state.pathParameters['id']!),
          routes: [
            // /confezione/<id>/modifica
            GoRoute(
              path: 'modifica',
              builder: (context, state) =>
                  AggiungiScreen(id: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    ),
  ],
);