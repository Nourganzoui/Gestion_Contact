import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/db_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailCtl = TextEditingController();
  final _pwdCtl = TextEditingController();
  String _error = '';
  bool _loading = false;

  Future<void> _register() async {
    setState(() { _error = ''; _loading = true; });
    final email = _emailCtl.text.trim();
    final pwd = _pwdCtl.text;
    if (email.isEmpty || pwd.isEmpty) {
      setState(() { _error = 'Remplis tous les champs'; _loading = false; });
      return;
    }

    final exists = await DBService.instance.getUserByEmail(email);
    if (exists != null) {
      setState(() { _error = 'Email déjà utilisé'; _loading = false; });
      return;
    }

    await DBService.instance.addUser({'email': email, 'password': pwd});
    setState(() { _loading = false; });
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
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
              if (!_loading) ElevatedButton(onPressed: _register, child: const Text("S'inscrire")),
              if (_error.isNotEmpty) const SizedBox(height: 8),
              if (_error.isNotEmpty) Text(_error, style: const TextStyle(color: Colors.red)),
            ]),
          ),
        ),
      ),
    );
  }
}
