import 'package:flame/components.dart';
import 'package:flame_forge2d/flame_forge2d.dart';

import '../games/fostiator_game.dart';

/// El suelo del escenario: un cuerpo estatico (un segmento horizontal muy
/// largo) con la textura de piedra dibujada encima.
class Suelo extends BodyComponent with ContactCallbacks {
  /// Mitad del largo del segmento fisico, en metros.
  static const double mitadLargo = 50;

  /// Alto de la textura en metros: ocupa el 28% inferior de la pantalla.
  static const double altoTextura = FostiatorGame.altoVisible * 0.28;

  /// La linea que se pisa esta a media altura de la textura (el suelo esta
  /// dibujado con algo de perspectiva: se ven las losas desde arriba).
  static const double pisada = 0.5;

  Suelo({required double y}) {
    renderBody = false;
    priority = -1; // se dibuja por detras de los luchadores

    shapeSpecs = [
      ShapeSpec(
        Segment(point1: Vector2(-mitadLargo, 0), point2: Vector2(mitadLargo, 0)),
        ShapeDef(material: SurfaceMaterial(friction: 0.8)),
      ),
    ];

    bodyDef = BodyDef(position: Vector2(0, y), userData: this);
  }

  @override
  Future<void> onLoad() async {
    // La imagen se puede repetir a lo ancho sin que se note la union.
    final sprite = await gameRef.loadSprite('assets/images/escenario/suelo.jpg');
    final anchoBaldosa = altoTextura * sprite.srcSize.x / sprite.srcSize.y;
    final repeticiones = (mitadLargo / anchoBaldosa).ceil();

    for (var i = -repeticiones; i < repeticiones; i++) {
      add(
        SpriteComponent(
          sprite: sprite,
          // Un pelin mas ancha de la cuenta para que no asome ninguna rendija.
          size: Vector2(anchoBaldosa + 0.02, altoTextura),
          position: Vector2(i * anchoBaldosa, -altoTextura * pisada),
        ),
      );
    }
    return super.onLoad();
  }
}
