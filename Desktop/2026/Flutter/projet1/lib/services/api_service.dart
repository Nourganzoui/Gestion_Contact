import 'dart:convert';
import "package:http/http.dart" as http;
import '../models/person.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2:8000";

  Future<List<Person>> getPersons() async {
    final response = await http.get(Uri.parse("$baseUrl/personnes"));

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Person.fromJson(e)).toList();
    } else {
      throw Exception("Erreur de chargement");
    }
  }

  Future<void> addPerson(Person person) async {
    final response = await http.post(
      Uri.parse("$baseUrl/personnes"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(person.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  Future<void> deletePerson(int id) async {
    final response =
        await http.delete(Uri.parse("$baseUrl/personnes/$id"));

    if (response.statusCode != 200) {
      throw Exception("Erreur suppression");
    }
  }
}
