import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:proyecto/models/game.dart';
import 'package:proyecto/repositories/game_repository.dart';

import 'services/imagen_service.dart';

class FormularioJuego extends StatefulWidget {
  final GameRepository repository;
  final Game? game; // null = crear, con valor = editar
  const FormularioJuego({super.key, required this.repository, this.game});

  @override
  State<FormularioJuego> createState() => _FormularioJuegoState();
}

class _FormularioJuegoState extends State<FormularioJuego> {
  final formKey = GlobalKey<FormState>();
  final ImagenService servicioImg = ImagenService();
  Uint8List? imagenPC;
  String? imagenEnlc;
  late TextEditingController nombreCtrl;
  late TextEditingController notaCtrl;
  late TextEditingController comentarioCtrl;
  late TextEditingController backgroundCtrl;
  late EstadoJuego estado;

  @override
  void initState() {
    super.initState();
    final g = widget.game;
    nombreCtrl = TextEditingController(text: g?.name ?? '');
    notaCtrl = TextEditingController(text: g?.notaPersonal?.toString() ?? '');
    comentarioCtrl = TextEditingController(text: g?.comentario ?? '');
    backgroundCtrl = TextEditingController(text: g?.backgroundImage ?? '');
    estado = g?.estado ?? EstadoJuego.pendiente;
    imagenEnlc = widget.game?.backgroundImage ?? '';
    imagenPC = widget.game?.imagenPC;
  }

  @override
  void dispose() {
    nombreCtrl.dispose();
    notaCtrl.dispose();
    comentarioCtrl.dispose();
    backgroundCtrl.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (!formKey.currentState!.validate()) return;
    final String nombre = nombreCtrl.text.trim();
    final String comentario = comentarioCtrl.text;
    final double? nota = double.tryParse(notaCtrl.text.replaceAll(',', '.'));
    final String background = backgroundCtrl.text;
    final Uint8List? imagen_pc = imagenPC;

    if (widget.game == null) {
      Game g = Game(
        id: DateTime.now().millisecondsSinceEpoch,
        name: nombre,
        notaPersonal: nota,
        estado: estado,
        comentario: comentario,
        backgroundImage: background,
        imagenPC: imagen_pc
      );
      await widget.repository.saveGame(g);
    } else {
      await widget.repository.saveGame(
        widget.game!.copyWith(
          name: nombre,
          comentario: comentario,
          notaPersonal: nota,
          estado: estado,
          backgroundImage: background,
          imagenPC: imagen_pc,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> seleccionarImagen() async {
    Uint8List? img = await servicioImg.seleccionarImagen();
    if (img == null || !mounted) return;
    setState(() {
      imagenPC = img;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game == null ? 'Nuevo juego' : 'Editar juego'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (nombre) {
                  if (nombre == null || nombre.trim().isEmpty) {
                    return "Este campo es obligatorio";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: notaCtrl,
                decoration: const InputDecoration(labelText: 'Nota (0-10)'),
                keyboardType: TextInputType.number,
                validator: (nota) {
                  if (nota != null && nota.trim().isNotEmpty) {
                    double? notaParseada = double.tryParse(
                      nota.replaceAll(',', '.'),
                    );
                    if (notaParseada == null) {
                      return "Introduce una nota valida";
                    }
                    if (notaParseada < 0 || notaParseada > 10) {
                      return "Debes introducir un valor entre 0 y 10";
                    }
                  }

                  return null;
                },
              ),
              DropdownButtonFormField<EstadoJuego>(
                initialValue: estado,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: EstadoJuego.values.map((e) {
                  return DropdownMenuItem(value: e, child: Text(e.name));
                }).toList(),
                onChanged: (estadoActual) {
                  setState(() {
                    estado = estadoActual!;
                  });
                },
              ),
              TextFormField(
                controller: comentarioCtrl,
                decoration: const InputDecoration(labelText: 'Comentario'),
                maxLines: 3,
                validator: (comentario) {
                  if (comentario != null && comentario.length > 200) {
                    return "El comentario como maximo puede tener 200 caracteres";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              if (widget.game?.backgroundImage == null ||
                  widget.game!.backgroundImage!.isEmpty) ...[
                if (imagenPC != null)
                  Image.memory(
                    imagenPC!,
                    width: 360,
                    height: 360,
                    fit: BoxFit.cover,
                  ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: seleccionarImagen,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Seleccionar JPEG'),
                ),
              ] else ...[
                Image.network(
                  (imagenEnlc == null || imagenEnlc!.isEmpty)
                      ? "https://cdn-icons-png.flaticon.com/512/17003/17003579.png"
                      : imagenEnlc!,
                  width: 360,
                  height: 360,
                  //fit: BoxFit.cover,
                ),
                TextFormField(
                  controller: backgroundCtrl,
                  onChanged: (value) {
                    setState(() {
                      imagenEnlc = value;
                    });
                  },
                  decoration: const InputDecoration(labelText: 'Caratula'),
                ),
              ],

              const SizedBox(height: 20),
              FilledButton(onPressed: guardar, child: const Text('Guardar')),
            ],
          ),
        ),
      ),
    );
  }
}
