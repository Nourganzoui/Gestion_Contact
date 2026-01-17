import 'package:flutter/material.dart';
import '../models/person.dart';
import '../services/api_service.dart';
import 'add_person_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();
  late Future<List<Person>> persons;

  @override
  void initState() {
    super.initState();
    persons = apiService.getPersons();
  }

  void refresh() {
    setState(() {
      persons = apiService.getPersons();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Contacts")),
      body: FutureBuilder<List<Person>>(
        future: persons,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Aucun contact"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final person = snapshot.data![index];

              return Dismissible(
                key: Key(person.id.toString()),
                background: Container(color: Colors.red),
                onDismissed: (_) async {
                  await apiService.deletePerson(person.id!);
                  refresh();
                },
                child: ListTile(
                  title: Text("${person.nom} ${person.prenom}"),
                  subtitle: Text(person.telephone),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddPersonScreen()),
          );
          refresh();
        },
      ),
    );
  }
}
