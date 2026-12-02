import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:proyecto/models/game.dart';

class RawgService {
  final String baseUrl =
      "https://api.rawg.io/api/games?key=${dotenv.env['RAWG_API_KEY']}&page_size=40";

  Future<List<Game>> getAllGames() async {
    try {
      final respuesta = await http
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 10));

      if (respuesta.statusCode != 200) {
        throw Exception('Error HTTP ${respuesta.statusCode}');
      }
      final datos = jsonDecode(respuesta.body) as Map<String, dynamic>;
      final results = datos['results'] as List<dynamic>;
      final juegos = results
          .map((json) => Game.fromJson(json))
          .toList();
      return juegos;
    } on TimeoutException {
      throw TimeoutException(
        'La petición ha tardado demasiado. Inténtalo de nuevo.',
      );
    } catch (e) {
      throw Exception('No se han podido cargar los juegos ${e.toString()}');
    }
  }
}
