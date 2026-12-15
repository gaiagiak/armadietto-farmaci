import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

/// Punto di partenza dell'app, come main.ts in Angular.
/// ProviderScope, in cima all'albero, rende disponibili i provider
/// di Riverpod a tutti i widget (come un InheritedWidget).
/// Più avanti qui inizializzeremo anche Hive.
void main() {
  runApp(const ProviderScope(child: App()));
}
