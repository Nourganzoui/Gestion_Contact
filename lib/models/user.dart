class User {
  final int? id; // DB autoincrement
  final String email;
  final String password; // For demo only. Hash in production.

  User({this.id, required this.email, required this.password});

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'email': email,
        'password': password,
      };

  factory User.fromMap(Map<String, dynamic> m) =>
      User(id: m['id'] as int?, email: m['email'], password: m['password']);
}
