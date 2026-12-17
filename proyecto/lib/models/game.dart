import 'dart:typed_data';
import 'dart:convert';

enum EstadoJuego { pendiente, jugando, completado }

class Game {
  final int id;
  final String name;
  final String? released;
  final String? backgroundImage;
  final double? rating;
  static const int maxRating = 5;
  //Añadidos por mi (fuera del json)
  final EstadoJuego estado;
  final double? notaPersonal;
  final String? comentario;
  final Uint8List? imagenPC;
  final String? idVideo;

  const Game({
    required this.id,
    required this.name,
    this.released,
    this.backgroundImage,
    this.rating,
    this.estado = EstadoJuego.pendiente,
    this.notaPersonal,
    this.comentario,
    this.imagenPC,
    this.idVideo,
  });

  Game copyWith({
    int? id,
    String? name,
    String? released,
    String? backgroundImage,
    double? rating,
    EstadoJuego? estado,
    double? notaPersonal,
    String? comentario,
    Uint8List? imagenPC,
    String? idVideo,
  }) {
    return Game(
      id: id ?? this.id,
      name: name ?? this.name,
      released: released ?? this.released,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      rating: rating ?? this.rating,
      estado: estado ?? this.estado,
      notaPersonal: notaPersonal ?? this.notaPersonal,
      comentario: comentario ?? this.comentario,
      imagenPC: imagenPC ?? this.imagenPC,
      idVideo: idVideo ?? this.idVideo,
    );
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    Uint8List? bytes;
    final rawImagen = json['imagen_pc'];
    if (rawImagen is List) {
      //Para que no pete cuando imagen_pc sea null
      bytes = Uint8List.fromList(rawImagen.cast<int>());
    } else if (rawImagen is String && rawImagen.isNotEmpty) {
      bytes = base64Decode(rawImagen);
    }
    return Game(
      id: json['id'] as int,
      name: json['name'] as String,
      released: json['released'] as String?,
      backgroundImage: json['background_image'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      estado: EstadoJuego.values.firstWhere(
        (e) => e.name == json['estado'],
        orElse: () => EstadoJuego.pendiente,
      ),
      notaPersonal: (json['nota_personal'] as num?)?.toDouble(),
      comentario: json['comentario'] as String?,
      imagenPC: bytes,
      idVideo: json['id_video'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'released': released,
      'background_image': backgroundImage,
      'rating': rating,
      'estado': estado.name,
      'nota_personal': notaPersonal,
      'comentario': comentario,
      'imagen_pc': imagenPC != null ? base64Encode(imagenPC!) : null,
      'id_video': idVideo,
    };
  }
}
