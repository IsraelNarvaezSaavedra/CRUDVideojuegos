import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

class ImagenService {
  Future<Uint8List?> seleccionarImagen() async {
    final picker = ImagePicker();
    final archivo = await picker.pickImage(source: ImageSource.gallery);
    if (archivo == null) {
      return null;
    }
    return await archivo.readAsBytes();
  }

  img.Image decodificarJpeg(Uint8List bytes) {
    final imagen = img.decodeJpg(bytes);
    if (imagen == null) {
      throw const FormatException('El archivo no es una imagen JPEG válida.');
    }
    return imagen;
  }
}
