import 'package:flutter/widgets.dart';

/// Limita la larghezza del contenuto e lo centra.
/// Su telefono non cambia nulla (lo schermo è già più stretto).
class LarghezzaMassima extends StatelessWidget {
  const LarghezzaMassima({super.key, required this.child});

  final Widget child;

  static const double massima = 700;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: massima),
        child: child,
      ),
    );
  }
}