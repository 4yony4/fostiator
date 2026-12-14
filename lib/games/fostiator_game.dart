import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_forge2d/flame_forge2d.dart';

import '../actors/Luchador.dart';
import '../objects/Fondo.dart';
import '../objects/Suelo.dart';
import '../objects/Wall.dart';

class FostiatorGame extends Forge2DGame with HasKeyboardHandlerComponents{
  /// Metros de mundo que caben SIEMPRE en el alto de la pantalla, sea cual sea
  /// el dispositivo. Un luchador de ~1.8 m ocupa asi algo mas de un tercio.
  static const double altoVisible = 5.0;

  /// Altura (y del mundo, positiva hacia abajo) de la linea donde se pisa.
  /// La camara esta centrada en (0, 0): la pantalla va de y = -2.5 a y = 2.5.
  static const double ySuelo = 1.8;

  Wall? _paredIzquierda;
  Wall? _paredDerecha;
  bool _blCargado = false;

  FostiatorGame() : super(gravity: Vector2(0, 10));

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Fondo animado: va en el "backdrop" de la camara, detras del mundo.
    camera.backdrop.add(Fondo());

    // Mundo fisico: de momento solo el suelo y dos paredes invisibles.
    world.add(Suelo(y: ySuelo));
    _blCargado = true;
    _reconstruirParedes();

    camera.viewport.add(FpsTextComponent());

    // El luchador, plantado a la izquierda del escenario.
    world.add(Luchador(posicion: Vector2(-1.5, ySuelo), grupo: -1));
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Escala fija: el alto de la pantalla son siempre [altoVisible] metros.
    metersToPixels = size.y / altoVisible;
    if (_blCargado) {
      _reconstruirParedes();
    }
  }

  /// Las paredes van pegadas a los bordes de la pantalla, asi que se
  /// recolocan cada vez que cambia el tamaño (giro, pantalla completa...).
  void _reconstruirParedes() {
    final mitadAncho = size.x / metersToPixels / 2;
    const arriba = -50.0; // muy por encima de la pantalla: nadie salta fuera
    final izqArriba = Vector2(-mitadAncho, arriba);
    final izqAbajo = Vector2(-mitadAncho, ySuelo);
    final derArriba = Vector2(mitadAncho, arriba);
    final derAbajo = Vector2(mitadAncho, ySuelo);

    if (_paredIzquierda == null) {
      _paredIzquierda = Wall(izqArriba, izqAbajo, "izquierda");
      _paredDerecha = Wall(derArriba, derAbajo, "derecha");
      world.addAll([_paredIzquierda!, _paredDerecha!]);
    } else {
      _paredIzquierda!.mover(izqArriba, izqAbajo);
      _paredDerecha!.mover(derArriba, derAbajo);
    }
  }
}
