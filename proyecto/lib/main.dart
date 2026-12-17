import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:proyecto/repositories/game_repository.dart';
import 'package:sembast/sembast_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:proyecto/models/game.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import 'screens/formulario_juego.dart';
import 'screens/pantalla_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  final dir = await getApplicationDocumentsDirectory();
  final db = await databaseFactoryIo.openDatabase(
    p.join(dir.path, 'juegos.db'),
  );
  runApp(MainApp(repository: GameRepository(db: db)));
}

class MainApp extends StatelessWidget {
  final GameRepository repository;
  MainApp({super.key, required this.repository});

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
      home: PantallaPrincipal(repository: repository),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  final GameRepository repository;
  const PantallaPrincipal({super.key, required this.repository});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  late Stream<List<Game>> juegosStream;

  @override
  void initState() {
    super.initState();
    juegosStream = widget.repository.listenList(); // se crea UNA vez     
  }



  Future<void> confirmarBorrado(Game juego) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar juego'),
        content: Text('¿Seguro que quieres eliminar ${juego.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      setState(() async {
        await widget.repository.removeGame(juego);
      });
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Se ha borrado correctamente')),
      );
    }
  }

  void abrirFormulario(Game? juego) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FormularioJuego(repository: widget.repository, game: juego),
      ),
    );
  }

  void abrirApi() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PantallaApi(repository: widget.repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis videojuegos')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Game>>(
              stream: juegosStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final juegos = snapshot.data!;
                if (juegos.isEmpty) {
                  return const Center(
                    child: Text('No tienes juegos guardados'),
                  );
                }
                return ListView(
                  children: juegos.map((juego) {
                    return Card(
                      child: ListTile(
                        leading: juego.imagenPC != null
                            ? Image.memory(
                                juego.imagenPC!,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                juego.backgroundImage ?? "https://cdn-icons-png.flaticon.com/512/5220/5220262.png",
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                        title: Text(juego.name),
                        subtitle: Text(
                          "${juego.estado.name}; Lanzado en: ${juego.released ?? "Unk"}; Comentario: ${juego.comentario ?? "Unk"}; Tu nota: ${juego.notaPersonal ?? "Unk"}/10; Nota general: ${juego.rating ?? "Unk"}/${Game.maxRating}",
                        ),
                        onTap: () => abrirFormulario(juego),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (juego.idVideo != null &&
                                juego.idVideo!.isNotEmpty)
                              (IconButton(
                                icon: const Icon(Icons.play_arrow_rounded),
                                onPressed: () async {
                                  final controllerYT =
                                      YoutubePlayerController.fromVideoId(
                                        videoId: juego.idVideo!,
                                        autoPlay: true,
                                        params: const YoutubePlayerParams(
                                          showFullscreenButton: true,
                                        ),
                                      );
                                  try {
                                    await showDialog(
                                      context: context,
                                      builder: (context) => Dialog(
                                        backgroundColor: Colors.black,
                                        child: AspectRatio(
                                          aspectRatio: 16 / 9,
                                          child: YoutubePlayer(
                                            controller: controllerYT,
                                          ),
                                        ),
                                      ),
                                    );
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Error al abrir el reproductor.',
                                        ),
                                      ),
                                    );
                                  }
                                  await controllerYT.pauseVideo();
                                  await controllerYT.close();
                                },
                              )),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => confirmarBorrado(juego),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FilledButton.icon(
                  onPressed: () => abrirFormulario(null),
                  icon: const Icon(Icons.add),
                  label: const Text('Crear'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 16, 184, 24),
                    foregroundColor: Colors.white,
                  ),
                ),
                FilledButton.icon(
                  onPressed: abrirApi,
                  icon: const Icon(Icons.add_to_photos_outlined),
                  label: const Text('Desde la API'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 33, 194, 243),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
