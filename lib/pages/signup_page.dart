//signup_page
import 'package:flutter/material.dart';                   // Import des widgets et outils Flutter
import 'package:go_router/go_router.dart';                // Import pour la navigation GoRouter
import '../main.dart';                                    // Import du fichier main (contient usersList)

class SignupPage extends StatefulWidget {                 // Définition de la page d'inscription (StatefulWidget)
  const SignupPage({super.key});                         // Constructeur avec clé optionnelle

  @override
  State<SignupPage> createState() => _SignupPageState();  // Création du state associé
}

class _SignupPageState extends State<SignupPage> {        // Classe qui gère l'état de SignupPage
  final _formKey = GlobalKey<FormState>();                // Clé permettant de valider le formulaire

  final firstNameCtrl = TextEditingController();          // Contrôleur du champ Nom
  final lastNameCtrl = TextEditingController();           // Contrôleur du champ Prénom
  final phoneCtrl = TextEditingController();              // Contrôleur du champ Téléphone
  final emailCtrl = TextEditingController();              // Contrôleur du champ Email
  final passCtrl = TextEditingController();               // Contrôleur du champ Mot de passe

  String errorMsg = "";                                   // Message d'erreur affiché si problème

  void register() {                                       // Fonction d'inscription
    if (!_formKey.currentState!.validate()) return;       // Vérifie les champs du formulaire (obligatoires)

    final email = emailCtrl.text.trim();                  // Récupère l'email (sans espaces)
    final exists = usersList.any((u) => u["email"] == email);  
    // Vérifie si un utilisateur avec le même email existe déjà

    if (exists) {                                         // Si email déjà utilisé
      setState(() => errorMsg = "Cet utilisateur existe déjà");
      return;                                             // Stoppe l'inscription
    }

    usersList.add({                                       // Ajoute un nouvel utilisateur dans la liste
      "firstName": firstNameCtrl.text.trim(),
      "lastName": lastNameCtrl.text.trim(),
      "phone": phoneCtrl.text.trim(),
      "email": email,
      "password": passCtrl.text.trim(),
    });

    ScaffoldMessenger.of(context).showSnackBar(           // Message de succès
      const SnackBar(content: Text("Compte créé avec succès !")),
    );

    context.go('/');                                      // Retour à la page Login après inscription
  }

  @override
  Widget build(BuildContext context) {                    // Construction de l’UI
    return Scaffold(                                      // Structure principale de la page
      appBar: AppBar(title: const Text("Créer un compte")), // Barre d'app avec titre
      body: Center(                                       // Centre le contenu
        child: SizedBox(                                  // Définit une largeur fixe
          width: 350,
          child: Form(                                    // Début du formulaire
            key: _formKey,                                // Clé permettant validation
            child: ListView(                              // Liste verticale scrollable
              shrinkWrap: true,                           // Ajuste la hauteur au contenu
              children: [
                TextFormField(                            // Champ Nom
                  controller: firstNameCtrl,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(), labelText: "Nom"),
                  validator: (v) => v!.isEmpty ? "Nom obligatoire" : null,
                ),
                const SizedBox(height: 12),               // Espace vertical

                TextFormField(                            // Champ Prénom
                  controller: lastNameCtrl,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(), labelText: "Prénom"),
                  validator: (v) => v!.isEmpty ? "Prénom obligatoire" : null,
                ),
                const SizedBox(height: 12),

                TextFormField(                            // Champ Téléphone
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,      // Clavier numérique
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(), labelText: "Téléphone"),
                  validator: (v) => v!.isEmpty ? "Téléphone obligatoire" : null,
                ),
                const SizedBox(height: 12),

                TextFormField(                            // Champ Email
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(), labelText: "Email"),
                  validator: (v) => v!.isEmpty ? "Email obligatoire" : null,
                ),
                const SizedBox(height: 12),

                TextFormField(                            // Champ mot de passe
                  controller: passCtrl,
                  obscureText: true,                      // Cache le texte
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(), labelText: "Mot de passe"),
                  validator: (v) => v!.isEmpty ? "Mot de passe obligatoire" : null,
                ),
                const SizedBox(height: 12),

                if (errorMsg.isNotEmpty)                  // Affiche erreur si existante
                  Text(errorMsg, style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 12),

                ElevatedButton(                           // Bouton création de compte
                  onPressed: register,                    // Action → register()
                  child: const Text("Créer un compte"),
                ),

                TextButton(                               // Bouton retour vers login
                  onPressed: () => context.go('/'),
                  child: const Text("Déjà un compte ? Se connecter"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
