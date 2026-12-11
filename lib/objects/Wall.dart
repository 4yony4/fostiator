import 'package:flame_forge2d/flame_forge2d.dart';

/// Pared invisible: un segmento estatico entre [start] y [end].
class Wall extends BodyComponent with ContactCallbacks {
  Vector2 start;
  Vector2 end;
  String sLado;

  Wall(this.start, this.end, this.sLado) {
    renderBody = false;
  }

  @override
  Body createBody() {
    final shapeDef = ShapeDef(material: SurfaceMaterial(friction: 0.3));
    final bodyDef = BodyDef(position: Vector2.zero(), userData: this);

    return world.createBody(bodyDef)
      ..createShape(Segment(point1: start, point2: end), shapeDef);
  }

  /// Mueve la pared a un nuevo segmento. El componente es siempre el mismo;
  /// solo se sustituye su cuerpo fisico (el viejo se destruye aqui mismo).
  void mover(Vector2 nuevoStart, Vector2 nuevoEnd) {
    start = nuevoStart;
    end = nuevoEnd;
    if (isLoaded) {
      world.destroyBody(body);
      body = createBody();
    }
  }
}
