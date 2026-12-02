import 'dart:async';

import 'package:proyecto/repositories/game_repository.dart';
import 'package:flutter/material.dart';
import 'package:proyecto/models/game.dart';
import 'package:proyecto/services/rawg_service.dart';

class PantallaApi extends StatefulWidget {
  final GameRepository repository;

  const PantallaApi({super.key, required this.repository});

  @override
  State<PantallaApi> createState() => _PantallaApi();
}

class _PantallaApi extends State<PantallaApi> {
  List<Game> juegos = [];
  bool cargando = false;
  RawgService rawgService = RawgService();

  Future<void> cargarJuegos() async {
    if (cargando) {
      return;
    }
    setState(() {
      cargando = true;
    });

    try {
      List<Game> resultado = await rawgService.getAllGames();
      if (!mounted) {
        return;
      }
      setState(() {
        juegos = resultado;
      });
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La petición ha tardado demasiado. Inténtalo de nuevo.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudieron cargar los juegos: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  Future<void> guardar(Game juego) async {
    if (await widget.repository.gameExist(juego)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${juego.name} ya lo tenias añadido'),
          duration: const Duration(milliseconds: 700),
        ),
      );
    } else {
      await widget.repository.saveGame(juego);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${juego.name} añadido a tu lista'),
          duration: const Duration(milliseconds: 700),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    IconData icono;
    Color color;
    String titulo;
    String descripcion;

    if (cargando) {
      icono = Icons.sync;
      color = Colors.amber;
      titulo = 'Consultando API...';
      descripcion = 'Esperando respuesta del servidor...';
    } else if (juegos.isNotEmpty) {
      icono = Icons.check_circle;
      color = Colors.green;
      titulo = 'Juegos cargados';
      descripcion = '${juegos.length} juegos disponibles';
    } else {
      icono = Icons.wifi_off;
      color = Colors.amber;
      titulo = 'Sin juegos cargados';
      descripcion = 'Pulsa el botón para consultar la API.';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD de videojuegos'),
        centerTitle: false,
        backgroundColor: const Color(0xFF0F172A),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TARJETA DE ESTADO DE LA PETICIÓN.
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(icono, color: color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titulo,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            descripcion,
                            style: const TextStyle(color: Color(0xFFCBD5E1)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // LISTA DINÁMICA DE JUEGOS.
              Expanded(
                child: cargando
                    ? const Center(child: CircularProgressIndicator())
                    : juegos.isEmpty
                    ? const Center(
                        child: Text('Pulsa el botón para cargar juegos'),
                      )
                    : ListView(
                        children: juegos.map((juego) {
                          return Card(
                            child: ListTile(
                              leading: Image.network(
                                juego.backgroundImage ?? "https://cdn-icons-png.flaticon.com/512/5220/5220262.png",
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(
                                    width: 55,
                                    height: 55,
                                    child: Icon(Icons.broken_image, size: 35),
                                  );
                                },
                              ),
                              title: Text(juego.name),
                              subtitle: Text(
                                '${juego.rating ?? "Unknown"}/${Game.maxRating} - ${juego.released ?? "Unknown"}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Colors.green,
                                ),
                                onPressed: () => guardar(juego),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: cargando ? null : cargarJuegos,
                  icon: const Icon(Icons.rocket_launch),
                  label: const Text('Explorar juegos'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
