import 'package:flame/components.dart';
import 'package:flame/parallax.dart';
import 'package:flutter/painting.dart';

/// Fondo del escenario hecho con Parallax: varias capas, de la mas lejana a
/// la mas cercana, cada una con su propia velocidad.
///
/// Todas las imagenes se escalan al alto de la pantalla y se repiten a lo
/// ancho. La velocidad real de cada capa es:
///     parallax.baseVelocity * velocityMultiplier de la capa
class Fondo extends ParallaxComponent {
  /// Velocidad base en pixeles por segundo.
  static final Vector2 velocidadBase = Vector2(10, 0);

  @override
  Future<void> onLoad() async {
    parallax = Parallax([
      await _capa('cielo.jpg', velocidad: 0),
      await _capa('nubes.png', velocidad: 1), // lo unico que se mueve solo
      await _capa('montanas.png', velocidad: 0),
      await _capa('templo.png', velocidad: 0),
      // Encima del templo, dos capas animadas: las llamas de las antorchas
      // y el brillo rojo de los ojos de las estatuas.
      await _capaAnimada('fuegos.png', fotogramas: 8, tiempoPorFotograma: 0.09),
      await _capaAnimada('ojos.png', fotogramas: 8, tiempoPorFotograma: 0.20),
    ], baseVelocity: velocidadBase);
  }

  Future<ParallaxLayer> _capa(String fichero, {required double velocidad}) {
    return ParallaxLayer.load(
      ParallaxImageData('assets/images/escenario/$fichero'),
      velocityMultiplier: Vector2(velocidad, 0),
      repeat: ImageRepeat.repeatX,
      alignment: Alignment.bottomCenter,
      fill: LayerFill.height,
      filterQuality: FilterQuality.medium,
      images: gameRef.images,
    );
  }

  /// Capa animada: el fichero es una hoja con todos los fotogramas en una
  /// sola fila, de izquierda a derecha.
  ///
  /// Cada fotograma mide 883 x 500: es el mismo lienzo que templo.png
  /// (1766 x 1000) a la mitad de resolucion. Como las capas se escalan al
  /// alto de la pantalla, con la misma alineacion y repeticion que el templo
  /// cada llama cae justo encima de su antorcha en cualquier pantalla.
  Future<ParallaxLayer> _capaAnimada(
    String fichero, {
    required int fotogramas,
    required double tiempoPorFotograma,
  }) {
    return ParallaxLayer.load(
      ParallaxAnimationData(
        'assets/images/escenario/$fichero',
        SpriteAnimationData.sequenced(
          amount: fotogramas,
          stepTime: tiempoPorFotograma, // segundos que dura cada fotograma
          textureSize: Vector2(883, 500),
        ),
      ),
      velocityMultiplier: Vector2.zero(), // quieta, igual que el templo
      repeat: ImageRepeat.repeatX,
      // Hay que ponerlo: si no, Flame alinea abajo a la izquierda y la capa
      // deja de coincidir con el templo.
      alignment: Alignment.bottomCenter,
      fill: LayerFill.height,
      filterQuality: FilterQuality.medium,
      images: gameRef.images,
    );
  }
}
