import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/db_service.dart';
import '../models/contact.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> _contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() { _loading = true; });
    final raw = await DBService.instance.getAllContacts();
    setState(() {
      _contacts = raw.map((m) => Contact.fromMap(m)).toList();
      _loading = false;
    });
  }

  Future<void> _delete(int id) async {
    await DBService.instance.deleteContact(id);
    await _loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => context.go('/login')),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/contact/new'),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
              ? const Center(child: Text('Aucun contact'))
              : ListView.builder(
                  itemCount: _contacts.length,
                  itemBuilder: (ctx, i) {
                    final c = _contacts[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(c.name),
                        subtitle: Text('${c.email}\n${c.phone}'),
                        isThreeLine: true,
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit), onPressed: () => context.go('/contact/edit/${c.id}')),
                          IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(c.id!)),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}
