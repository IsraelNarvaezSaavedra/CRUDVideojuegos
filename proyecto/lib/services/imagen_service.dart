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

  img.Image? decodificarJpeg(Uint8List bytes) {
    final imagen = img.decodeImage(bytes);
    if (imagen == null) {
      return null;
    }
    return imagen;
  }

  Uint8List? codificarImage(img.Image imge) {
    return img.encodeJpg(imge);
  }

  img.Image redimensionar(img.Image imagen) {
    const int anchoMaximo = 800;
    if (imagen.width <= anchoMaximo) {
      return imagen;
    }
    return img.copyResize(imagen, width: anchoMaximo);
  }

  
  //##Añado esta funcion pero comentada ya que es obligatoria pero en mi proyecto no es util##

  // Uint8List convertirAPng(img.Image imagen) {
  //   return img.encodePng(imagen);
  // }
  
}
