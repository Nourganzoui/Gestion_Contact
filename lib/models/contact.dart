class Contact {
  final int? id;
  final String name;
  final String email;
  final String phone;

  Contact({this.id, required this.name, required this.email, required this.phone});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'email': email,
        'phone': phone,
      };

  factory Contact.fromMap(Map<String, dynamic> m) => Contact(
        id: m['id'] as int?,
        name: m['name'],
        email: m['email'],
        phone: m['phone'],
      );
}
