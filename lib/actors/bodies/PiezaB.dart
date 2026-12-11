
import 'package:flame/components.dart';
import 'package:flame_forge2d/body_component.dart';
import 'package:flame_forge2d/flame_forge2d.dart';

import '../textures/PiezaT.dart';

class PiezaB extends BodyComponent {
  final String nombre;
  final Vector2 tamano;

  PiezaB(this.nombre, this.tamano, Vector2 posicion, {required int grupo}) {
    renderBody = false;
    shapeSpecs = [
      ShapeSpec(
        Polygon.box(tamano.x * 0.4, tamano.y * 0.45), // mitades, en metros
        ShapeDef(
          density: 60,
          material: SurfaceMaterial(friction: 0.6),
          // Mismo grupo negativo = las piezas de un luchador no chocan entre si.
          filter: Filter(groupIndex: grupo),
        ),
      ),
    ];
    bodyDef = BodyDef(type: BodyType.dynamic, position: posicion, userData: this);
  }

  @override
  Future<void> onLoad() {
    add(PiezaT(nombre, tamano));
    return super.onLoad();
  }
}