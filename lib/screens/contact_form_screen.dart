import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/db_service.dart';

class ContactFormScreen extends StatefulWidget {
  final String? contactId;
  const ContactFormScreen({this.contactId, super.key});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _nameCtl = TextEditingController();
  final _emailCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  bool _loading = false;
  bool _isEdit = false;
  int? _editingId;

  @override
  void initState() {
    super.initState();
    if (widget.contactId != null) {
      _isEdit = true;
      _loadContact();
    }
  }

  Future<void> _loadContact() async {
    setState(() { _loading = true; });
    final id = int.tryParse(widget.contactId!);
    if (id != null) {
      final raw = await DBService.instance.getContactById(id);
      if (raw != null) {
        _editingId = raw['id'] as int?;
        _nameCtl.text = raw['name'] ?? '';
        _emailCtl.text = raw['email'] ?? '';
        _phoneCtl.text = raw['phone'] ?? '';
      }
    }
    setState(() { _loading = false; });
  }

  Future<void> _save() async {
    final name = _nameCtl.text.trim();
    final email = _emailCtl.text.trim();
    final phone = _phoneCtl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le nom est requis')));
      return;
    }

    if (_isEdit && _editingId != null) {
      await DBService.instance.updateContact(_editingId!, {'name': name, 'email': email, 'phone': phone});
    } else {
      await DBService.instance.addContact({'name': name, 'email': email, 'phone': phone});
    }

    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifier contact' : 'Nouveau contact')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: 480,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(controller: _nameCtl, decoration: const InputDecoration(labelText: 'Nom')),
                  const SizedBox(height: 8),
                  TextField(controller: _emailCtl, decoration: const InputDecoration(labelText: 'Email')),
                  const SizedBox(height: 8),
                  TextField(controller: _phoneCtl, decoration: const InputDecoration(labelText: 'Téléphone')),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _save, child: const Text('Enregistrer')),
                ]),
              ),
            ),
    );
  }
}
