import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:proyecto/models/game.dart';
import 'package:proyecto/repositories/game_repository.dart';
<<<<<<< HEAD:proyecto/lib/formulario_juego.dart
import 'package:image/image.dart' as img;
=======
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
>>>>>>> f1cbe8f (he añadido las imagenes, falta terminar lo de los errores y mostrar el estado del video en cada momento):proyecto/lib/screens/formulario_juego.dart

import '../services/imagen_service.dart';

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
  String? datosImagen;
  late TextEditingController nombreCtrl;
  late TextEditingController notaCtrl;
  late TextEditingController comentarioCtrl;
  late TextEditingController backgroundCtrl;
  late EstadoJuego estado;
  late TextEditingController idVideoCtrl;

  @override
  void initState() {
    super.initState();
    final g = widget.game;
    nombreCtrl = TextEditingController(text: g?.name ?? '');
    notaCtrl = TextEditingController(text: g?.notaPersonal?.toString() ?? '');
    comentarioCtrl = TextEditingController(text: g?.comentario ?? '');
    backgroundCtrl = TextEditingController(text: g?.backgroundImage ?? '');
    estado = g?.estado ?? EstadoJuego.pendiente;
<<<<<<< HEAD:proyecto/lib/formulario_juego.dart
    imagenEnlc = widget.game?.backgroundImage ?? '';
    imagenPC = widget.game?.imagenPC;
    final bytes = imagenPC;
    if (bytes != null && bytes.isNotEmpty) {
      final formato = img.findFormatForData(bytes).name;
      final d = servicioImg.decodificarJpeg(bytes);
      //datosImagen = "${d?.width} x ${d?.height} Extension: $formato";
      datosImagen = "${d?.width} x ${d?.height}";
    }
=======
    imagenEnlc = g?.backgroundImage ?? '';
    imagenPC = g?.imagenPC;
    idVideoCtrl = TextEditingController(text: g?.idVideo ?? '');
>>>>>>> f1cbe8f (he añadido las imagenes, falta terminar lo de los errores y mostrar el estado del video en cada momento):proyecto/lib/screens/formulario_juego.dart
  }

  @override
  void dispose() {
    nombreCtrl.dispose();
    notaCtrl.dispose();
    comentarioCtrl.dispose();
    backgroundCtrl.dispose();
    idVideoCtrl.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (!formKey.currentState!.validate()) return;
    final String nombre = nombreCtrl.text.trim();
    final String comentario = comentarioCtrl.text;
    final double? nota = double.tryParse(notaCtrl.text.replaceAll(',', '.'));
    final String background = backgroundCtrl.text;
    final Uint8List? imagen_pc = imagenPC;
    String? idVideo = idVideoCtrl.text.trim();//enlace
    idVideo = YoutubePlayerController.convertUrlToId(idVideo);//id

    if (widget.game == null) {
      Game g = Game(
        id: DateTime.now().millisecondsSinceEpoch,
        name: nombre,
        notaPersonal: nota,
        estado: estado,
        comentario: comentario,
        backgroundImage: background,
        imagenPC: imagen_pc,
<<<<<<< HEAD:proyecto/lib/formulario_juego.dart
=======
        idVideo: idVideo,
>>>>>>> f1cbe8f (he añadido las imagenes, falta terminar lo de los errores y mostrar el estado del video en cada momento):proyecto/lib/screens/formulario_juego.dart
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
          idVideo: idVideo,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void error() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Error imagen corrupta')));
  }

  // void pasarImagenAPng() {
  //   final bytes = imagenPC;
  //   if (bytes == null) return;
  //
  //   final imagen = servicioImg.decodificarJpeg(bytes);
  //   if (imagen == null) {
  //     error();
  //     return;
  //   }
  //
  //   final png = servicioImg.convertirAPng(imagen);
  //   final formato = img.findFormatForData(png).name;
  //   setState(() {
  //     imagenPC = png;
  //     datosImagen = "${imagen.width} x ${imagen.height} Extension: $formato";
  //   });
  // }

  Future<void> seleccionarImagen() async {
    Uint8List? imge = await servicioImg.seleccionarImagen();

    if (imge == null || !mounted) return;
    try {
      final datos = servicioImg.decodificarJpeg(imge);
      if (datos == null || !mounted) return;
      final redimensionada = servicioImg.redimensionar(datos);
      final formato = img.findFormatForData(imge).name;
      setState(() {
        imagenPC = servicioImg.codificarImage(redimensionada);
        //datosImagen = "${redimensionada.width} x ${redimensionada.height} Extension: $formato";
        datosImagen = "${redimensionada.width} x ${redimensionada.height}";
      });
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El archivo seleccionado no es una imagen válida'),
        ),
      );
    }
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
                  Image.memory(imagenPC!, width: 360, height: 360),
                Text(datosImagen ?? ""),
                //const SizedBox(height: 20),
                // ElevatedButton.icon(
                //   onPressed: imagenPC == null ? null : pasarImagenAPng,
                //   icon: const Icon(Icons.folder_copy_rounded),
                //   label: const Text('Pasar a PNG'),
                // ),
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

              TextFormField(
                controller: idVideoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Enlace de YouTube',
                ),
                validator: (enlace) {
                  if (enlace != null && enlace.trim().isNotEmpty) {
                    final video = YoutubePlayerController.convertUrlToId(
                      enlace.trim(),
                    );
                    if (video == null) {
                      return 'No es un enlace de youtube';
                    } else {
                      return null;
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),
              FilledButton(onPressed: guardar, child: const Text('Guardar')),
            ],
          ),
        ),
      ),
    );
  }
}
