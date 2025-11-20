import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/db_service.dart';
import 'package:flutter_application_1/routes.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBService.instance.init(); // init SQLite DB
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Contact Manager',
      theme: ThemeData(primarySwatch: Colors.blue),
      routerConfig: router,
    );
  }
}
