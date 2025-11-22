//router
import 'package:go_router/go_router.dart';     // Import du package go_router pour gérer la navigation
import 'pages/login_page.dart';                // Import de la page de connexion
import 'pages/signup_page.dart';               // Import de la page d'inscription
import 'pages/home_contacts_page.dart';        // Import de la page d'accueil des contacts

// Déclaration du routeur principal de l'application
final GoRouter appRouter = GoRouter(
  routes: [                                   // Liste des routes de l'application
    GoRoute(
      path: '/',                              // Chemin de la route (URL)
      builder: (context, state) => const LoginPage(),  // Page affichée à ce chemin
    ),
    GoRoute(
      path: '/signup',                        // Route vers la page d'inscription
      builder: (context, state) => const SignupPage(), // Page SignupPage
    ),
    GoRoute(
      path: '/home',                          // Route vers la page d'accueil
      builder: (context, state) => const HomeContactsPage(), // Page HomeContactsPage
    ),
  ],
);
