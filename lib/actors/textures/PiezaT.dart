import 'package:flame/components.dart';

import '../../games/fostiator_game.dart';

class PiezaT extends SpriteComponent with HasGameRef<FostiatorGame> {
  final String nombre;
  PiezaT(this.nombre, Vector2 tamano) : super(size: tamano, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    // Ruta completa: con la corta el juego arranca en negro.
    sprite = await gameRef.loadSprite('assets/images/luchador/$nombre.png');
  }
}
