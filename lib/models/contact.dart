// Classe représentant un contact dans l'application
class Contact {
  //id est peut etre null 
  int? id;
  String name;
  String phone;

  // Constructeur de la classe Contact
  // - id est nullable
  // - name et phone sont obligatoires
  Contact({this.id, required this.name, required this.phone});

  // Méthode permettant de convertir un objet Contact en Map(dictionnaire)
  // Utile pour insérer ou mettre à jour un contact dans la base SQLite
  Map<String, dynamic> toMap() {
    return {
      // On ajoute 'id' uniquement s'il n'est pas null
      if (id != null) 'id': id,

      // Les autres champs sont ajoutés obligatoirement
      'name': name,
      'phone': phone,
    };
  }

  // Factory permettant de créer un objet Contact à partir d'une Map
  // Utile lorsqu'on récupère des données depuis la base SQLite
  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],       // Récupération de l'id
      name: map['name'],   // Récupération du nom
      phone: map['phone'], // Récupération du numéro de téléphone
    );
  }
}
