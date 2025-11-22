//login_page
import 'package:flutter/material.dart';          // Import du package Flutter pour l'UI
import 'package:go_router/go_router.dart';       // Import pour la navigation via GoRouter
import '../main.dart';                           // Import du fichier main (pour accéder à usersList)

class LoginPage extends StatefulWidget {          // Déclaration d'un widget avec état (StatefulWidget)
  const LoginPage({super.key});                  // Constructeur avec une clé optionnelle

  @override
  State<LoginPage> createState() => _LoginPageState(); // Création du State associé
}

class _LoginPageState extends State<LoginPage> {     // Classe qui gère l'état du LoginPage
  final emailCtrl = TextEditingController();         // Contrôleur du champ Email
  final passCtrl = TextEditingController();          // Contrôleur du champ Mot de passe
  String errorMsg = "";                               // Message d'erreur affiché si login incorrect

  void login() {                                      // Fonction de connexion
    final email = emailCtrl.text.trim();             // Récupération de l'email (sans espaces)
    final pass = passCtrl.text.trim();               // Récupération du mot de passe (sans espaces)

    final user = usersList.firstWhere(               // Recherche d'un utilisateur dans la liste
      (u) => u["email"] == email && u["password"] == pass, // Condition email + mot de passe
      orElse: () => {},                              // Si non trouvé → renvoie un map vide
    );

    if (user.isNotEmpty) {                           // Si l'utilisateur existe
      context.go('/home');                           // Navigation vers la page d'accueil
    } else {
      setState(() => errorMsg = "Email ou mot de passe incorrect"); 
      // Sinon : mise à jour du message d'erreur
    }
  }

  @override
  Widget build(BuildContext context) {               // Méthode d'affichage du widget
    return Scaffold(                                 // Structure principale de la page
      body: Center(                                  // Centre tout le contenu de la page
        child: SizedBox(                             // Définit une taille fixe pour le formulaire
          width: 350,                                // Largeur du formulaire
          child: Column(                             // Organisation verticale des widgets
            mainAxisAlignment: MainAxisAlignment.center, // Centre verticalement
            children: [
              const Text("Connexion",                // Titre de la page
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),            // Espace vertical

              TextField(                             // Champ Email
                controller: emailCtrl,               // Attaché au contrôleur
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),      // Bordure visible
                  labelText: "Email",                // Label du champ
                ),
              ),
              const SizedBox(height: 12),            // Petit espace

              TextField(                             // Champ Mot de passe
                controller: passCtrl,                // Attaché au contrôleur mot de passe
                obscureText: true,                   // Cache le texte (••••••)
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),      // Bordure visible
                  labelText: "Mot de passe",         // Label du champ
                ),
              ),
              const SizedBox(height: 12),            // Espace

              if (errorMsg.isNotEmpty)               // Si un message d'erreur existe
                Text(errorMsg,                      // Affichage message d'erreur
                    style: const TextStyle(color: Colors.red)),

              const SizedBox(height: 12),            // Espace

              ElevatedButton(                        // Bouton connexion
                onPressed: login,                    // Action → appel de la fonction login()
                child: const Text("Se connecter"),
              ),

              TextButton(                            // Bouton lien vers inscription
                onPressed: () => context.go('/signup'), // Navigation vers signup
                child: const Text("Créer un compte"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
