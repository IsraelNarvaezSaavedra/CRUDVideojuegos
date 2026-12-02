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

  const Game({
    required this.id,
    required this.name,
    this.released,
    this.backgroundImage,
    this.rating,
    this.estado = EstadoJuego.pendiente,
    this.notaPersonal,
    this.comentario,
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
    );
  }

  factory Game.fromJson(Map<String, dynamic> json) {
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
    };
  }

  
}
