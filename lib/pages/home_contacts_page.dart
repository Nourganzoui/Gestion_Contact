import 'package:flutter/material.dart';        // Importe le framework d'interface Flutter
import 'package:go_router/go_router.dart';     // Importe GoRouter pour gérer la navigation
import '../services/db_helper.dart';           // Importe la classe DBHelper pour accéder à la base SQLite
import '../models/contact.dart';               // Importe le modèle Contact

class HomeContactsPage extends StatefulWidget { // Déclare un widget avec état (modifiable)
  const HomeContactsPage({super.key});         // Constructeur du widget

  @override
  State<HomeContactsPage> createState() => _HomeContactsPageState(); // Retourne l'état associé
}

class _HomeContactsPageState extends State<HomeContactsPage> { // Classe d’état du widget
  final TextEditingController nameCtrl = TextEditingController();   // Contrôleur du champ nom
  final TextEditingController phoneCtrl = TextEditingController();  // Contrôleur du champ téléphone
  final TextEditingController searchCtrl = TextEditingController(); // Contrôleur du champ recherche

  String searchQuery = "";       // Variable qui stocke le texte recherché
  List<Contact> contacts = [];   // Liste complète des contacts
  List<Contact> filteredContacts = []; // Liste filtrée selon la recherche

  @override
  void initState() {     // Méthode appelée au lancement de la page
    super.initState();   
    loadContacts();      // Charge les contacts depuis la base
  }

  @override
  void dispose() {       // Méthode appelée quand la page est détruite
    nameCtrl.dispose();  // Libère le contrôleur du nom
    phoneCtrl.dispose(); // Libère le contrôleur du téléphone
    searchCtrl.dispose();// Libère le contrôleur de recherche
    super.dispose();     // fait le nettoyage du parent
  }

  Future<void> loadContacts() async {                 // Charge les contacts depuis SQLite
    final loaded = await DBHelper.instance.getContacts(); // Récupère tous les contacts
    setState(() {                                      // Met à jour l’interface
      contacts = loaded;                               // Stocke la liste complète
      _filterContacts();                               // Met à jour la liste filtrée
    });
  }

  void _filterContacts() {             // Filtre les contacts selon la recherche
    final query = searchQuery.toLowerCase(); // Convertit la recherche en minuscules

    filteredContacts = query.isEmpty         // Si la recherche est vide →
        ? List.from(contacts)                // → on montre tous les contacts
        : contacts.where((c) {               // Sinon on filtre :
            return c.name.toLowerCase().contains(query) || // nom contient recherche
                c.phone.toLowerCase().contains(query);      // ou téléphone contient recherche
          }).toList();                        // Convertit en liste

    setState(() {});                          // Rafraîchit l’écran
  }

  Future<void> addContact() async {           // Fonction d’ajout d’un contact
    if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) { // Vérifie les champs
      if (!mounted) return;                   // Vérifie le contexte
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Remplissez le nom et le téléphone.")), // Message d’erreur
      );
      return;                                  // Arrête la fonction
    }

    final newContact = Contact(                // Crée un nouvel objet Contact
      name: nameCtrl.text.trim(),             // Nom sans espaces
      phone: phoneCtrl.text.trim(),           // Téléphone sans espaces
    );

    try {
      await DBHelper.instance.insertContact(newContact); // Insère le contact dans SQLite

      nameCtrl.clear();          // Vide le champ nom
      phoneCtrl.clear();         // Vide le champ téléphone

      await loadContacts();      // Recharge la liste

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contact ajouté.")), // Message de succès
      );
    } catch (e) {                 // Si erreur
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Erreur : $e"))); // Message d'erreur
    }
  }

  void editContact(Contact c) {     // Fonction pour modifier un contact
    final editName = TextEditingController(text: c.name);   // Champ nom pré-rempli
    final editPhone = TextEditingController(text: c.phone); // Champ téléphone pré-rempli

    showDialog(                       // Ouvre un popup
      context: context,
      builder: (dialogCtx) {          // Contenu du popup
        return AlertDialog(
          title: const Text("Modifier Contact"),  // Titre du popup
          content: Column(
            mainAxisSize: MainAxisSize.min,       // Ajuste la taille
            children: [
              TextField(                          // Champ nom
                controller: editName,
                decoration: const InputDecoration(labelText: "Nom"),
              ),
              const SizedBox(height: 12),         // Espace
              TextField(                          // Champ téléphone
                controller: editPhone,
                decoration: const InputDecoration(labelText: "Téléphone"),
                keyboardType: TextInputType.phone, // Clavier numérique
              ),
            ],
          ),
          actions: [                             // Boutons du popup
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);         // Ferme le popup
              },
              child: const Text("Annuler"),       // Bouton annuler
            ),
            ElevatedButton(
              onPressed: () async {               // Bouton enregistrer
                final updated = Contact(          // Nouveau contact modifié
                  id: c.id,                       // Garder l’id
                  name: editName.text.trim(),
                  phone: editPhone.text.trim(),
                );

                await DBHelper.instance.updateContact(updated); // Met à jour SQLite
                await loadContacts();                           // Recharge liste

                if (!mounted) return;
                Navigator.pop(dialogCtx);                       // Ferme popup

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Modification réussie")), // Message ok
                );
              },
              child: const Text("Enregistrer"),  // Texte bouton
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteContact(int id) async {   // Fonction de suppression
    final confirm = await showDialog<bool>(    // Demande confirmation
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),        // Titre popup
        content: const Text("Voulez-vous supprimer ce contact ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false), // Annuler
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),  // Confirmer
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );

    if (confirm == true) {                       // Si confirmé
      await DBHelper.instance.deleteContact(id); // Supprimer de SQLite
      await loadContacts();                      // Recharger liste

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Contact supprimé.")), // Message ok
      );
    }
  }

  @override
  Widget build(BuildContext context) { // Interface graphique
    return Scaffold(
      appBar: AppBar(                           // Barre du haut
        title: const Text("Contacts"),          // Titre
        actions: [
          IconButton(                           // Bouton déconnexion
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>( // Popup confirmation
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Déconnexion"),
                  content: const Text("Voulez-vous vraiment vous déconnecter ?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text("Annuler"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text("Se déconnecter"),
                    ),
                  ],
                ),
              );

              if (confirm == true) {        // Si confirmé
                context.go('/');            // Retour page login
              }
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),      // Marges internes
        child: Column(
          children: [
            Card(                                  // Carte du formulaire
              child: Padding(
                padding: const EdgeInsets.all(16), // Espace interne
                child: Column(
                  children: [
                    TextField(                     // Champ nom
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Nom",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),   // Espace
                    TextField(                     // Champ téléphone
                      controller: phoneCtrl,
                      decoration: const InputDecoration(
                        labelText: "Téléphone",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,       // Bouton large
                      child: ElevatedButton(
                        onPressed: addContact,      // Action ajouter
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text("Ajouter Contact"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            TextField(                             // Champ recherche
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: "Rechercher...",
                prefixIcon: Icon(Icons.search),    // Icône loupe
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {                 // Quand on tape quelque chose
                searchQuery = value.trim();        // Enregistre la recherche
                _filterContacts();                 // Filtre la liste
              },
            ),

            const SizedBox(height: 16),

            Expanded(                              // Liste des contacts
              child: filteredContacts.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.contacts, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text("Aucun contact trouvé",
                              style: TextStyle(fontSize: 18, color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(               // Génère la liste
                      itemCount: filteredContacts.length,
                      itemBuilder: (ctx, i) {
                        final c = filteredContacts[i]; // Contact courant

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: const CircleAvatar( // Avatar contact
                              child: Icon(Icons.person),
                            ),
                            title: Text(                // Nom
                              c.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(c.phone),    // Téléphone
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(             // Bouton modifier
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => editContact(c),
                                ),
                                IconButton(             // Bouton supprimer
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => deleteContact(c.id!),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
