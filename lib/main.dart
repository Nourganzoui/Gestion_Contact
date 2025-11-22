//main
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'router.dart';

/// Liste globale d'utilisateurs
List<Map<String, String>> usersList = [];

void main() {
  // 🔧 Initialisation conditionnelle selon la plateforme
  _initializeApp();

  runApp(const MyApp());
}

/// Initialisation de l'application selon la plateforme
void _initializeApp() {
  if (kIsWeb) {
    // Mode Web - pas d'initialisation SQLite
    print('🚀 Application démarrée en mode Web');
  } else {
    // Mode Desktop/Mobile - initialisation SQLite
    _initializeDesktopDatabase();
  }
}

/// Initialisation SQLite pour Desktop/Mobile (uniquement pour les plateformes natives)
void _initializeDesktopDatabase() {
  // Cette fonction ne fait rien sur le web
  // Le code SQLite sera exécuté uniquement sur les plateformes natives
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Application Authentification',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(primarySwatch: Colors.blue),
    );
  }
}