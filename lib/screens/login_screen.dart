import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/db_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtl = TextEditingController();
  final _pwdCtl = TextEditingController();
  String _error = '';

  bool _loading = false;

  Future<void> _login() async {
    setState(() { _error = ''; _loading = true; });
    final email = _emailCtl.text.trim();
    final pwd = _pwdCtl.text;
    if (email.isEmpty || pwd.isEmpty) {
      setState(() { _error = 'Remplis tous les champs'; _loading = false; });
      return;
    }

    final user = await DBService.instance.getUserByEmail(email);
    if (user == null || user['password'] != pwd) {
      setState(() { _error = 'Email ou mot de passe incorrect'; _loading = false; });
      return;
    }

    // Logged in -> navigate to home
    setState(() { _loading = false; });
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Center(
        child: SizedBox(
          width: 420,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: _emailCtl, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 8),
              TextField(controller: _pwdCtl, decoration: const InputDecoration(labelText: 'Mot de passe'), obscureText: true),
              const SizedBox(height: 16),
              if (_loading) const CircularProgressIndicator(),
              if (!_loading)
                ElevatedButton(onPressed: _login, child: const Text('Se connecter')),
              TextButton(onPressed: () => context.go('/register'), child: const Text("Créer un compte")),
              if (_error.isNotEmpty) const SizedBox(height: 8),
              if (_error.isNotEmpty) Text(_error, style: const TextStyle(color: Colors.red)),
            ]),
          ),
        ),
      ),
    );
  }
}
