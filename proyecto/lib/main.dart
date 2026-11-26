import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}
//Finalmente CRUD de videojuegos, llenar la bd con info de la API

/*Hacer una opcion de consultar y mostrar los juegos de la api con un boton verde con un + para poder añadir ese 
juego a la bd y luego fuera aparte una opcion de crear manualmente el juego*/

//Usar API RAWG https://rawg.io/apidocs

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
