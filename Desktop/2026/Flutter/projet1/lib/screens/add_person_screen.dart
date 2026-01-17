import 'package:flutter/material.dart';
import '../models/person.dart';
import '../services/api_service.dart';

class AddPersonScreen extends StatefulWidget {
  const AddPersonScreen({super.key});

  @override
  _AddPersonScreenState createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  String nom = '';
  String prenom = '';
  String telephone = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ajouter Contact")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: "Nom"),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
                onSaved: (v) => nom = v!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: "Prénom"),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
                onSaved: (v) => prenom = v!,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: "Téléphone"),
                validator: (v) => v!.isEmpty ? "Champ requis" : null,
                onSaved: (v) => telephone = v!,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                child: Text("Ajouter"),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    try {
                      await apiService.addPerson(
                        Person(nom: nom, prenom: prenom, telephone: telephone),
                      );
                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
