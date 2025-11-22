//db_helper
import 'package:sqflite/sqflite.dart';     // Import de sqflite pour gérer une base SQLite
import 'package:path/path.dart';           // Import pour construire des chemins de fichiers
import '../models/contact.dart';           // Import du modèle Contact

class DBHelper {
  DBHelper._();                            // Constructeur privé pour empêcher l'instanciation directe
  static final DBHelper instance = DBHelper._(); // Singleton : une seule instance pour toute l'app
  Database? _db;                           // Variable pour stocker la base de données

  Future<Database> get database async {     // Getter async pour accéder à la base
    if (_db != null) return _db!;           // Si déjà ouverte → retourner la base
    _db = await initDB();                   // Sinon → initialiser et ouvrir la base
    return _db!;                            // Retourner la base ouverte
  }

  Future<Database> initDB() async {         // Méthode pour initialiser la base
    final dbPath = await getDatabasesPath(); // Récupère le chemin du dossier des bases SQLite
    final path = join(dbPath, "contacts.db"); // Construit le chemin complet du fichier

    return await openDatabase(               // Ouvre ou crée la base SQLite
      path,                                  // Chemin du fichier
      version: 1,                            // Version de la base
      onCreate: (db, version) async {        // Se lance uniquement à la création
        await db.execute("""                 // Exécute la requête SQL de création
          CREATE TABLE contacts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,  // ID auto-incrémenté
            name TEXT NOT NULL,                    // Nom du contact
            phone TEXT NOT NULL                    // Téléphone du contact
          );
        """);
      },
    );
  }

  Future<List<Contact>> getContacts() async {  // Récupère tous les contacts
    final db = await database;                 // Accès à la base
    final res = await db.query(                // Exécute une requête SELECT
      "contacts",
      orderBy: "id DESC",                      // Trie par ID décroissant
    );
    return res.map((e) => Contact.fromMap(e)).toList(); // Convertit chaque map en Contact
  }

  Future<int> insertContact(Contact c) async { // Insère un contact dans la base
    final db = await database;                 // Accès à la base
    return await db.insert("contacts", c.toMap()); // Insert et retourne l'ID généré
  }

  Future<int> updateContact(Contact c) async { // Met à jour un contact
    final db = await database;                 // Accès à la base
    return await db.update(
      "contacts",                              // Table
      c.toMap(),                               // Nouvelles données
      where: "id = ?",                         // Condition WHERE
      whereArgs: [c.id],                       // Valeur pour '?'
    );
  }

  Future<int> deleteContact(int id) async {    // Supprime un contact par ID
    final db = await database;                 // Accès à la base
    return await db.delete(
      "contacts",                              // Table
      where: "id = ?",                         // Condition WHERE
      whereArgs: [id],                         // Valeur pour '?'
    );
  }
}
