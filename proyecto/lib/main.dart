import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(const MainApp());
}
//Finalmente CRUD de videojuegos, llenar la bd con info de la API

/*Hacer una opcion de consultar y mostrar los juegos de la api con un boton verde con un + para poder añadir ese 
juego a la bd y luego fuera aparte una opcion de crear manualmente el juego*/

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD de videojuegos',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6EE7B7),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: const PantallaPrincipal(),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipal();
}

class _PantallaPrincipal extends State<PantallaPrincipal>{
  List<Map<String, dynamic>> juegos = [];
  bool cargando = false;

  Future<>
}
