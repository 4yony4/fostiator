import 'package:flutter/services.dart';

/// Las teclas de UN luchador. Cada luchador recibe las suyas, y asi los dos
/// jugadores pueden compartir el mismo teclado.
class Controles {
  final LogicalKeyboardKey saltar, izquierda, derecha, agacharse;
  final LogicalKeyboardKey punoLejos, punoCerca, patadaLejos, patadaCerca;

  const Controles({
    required this.saltar,
    required this.izquierda,
    required this.derecha,
    required this.agacharse,
    required this.punoLejos,
    required this.punoCerca,
    required this.patadaLejos,
    required this.patadaCerca,
  });

  /// Jugador 1, a la izquierda del teclado:
  /// W A D X para moverse · Q E puños · Z C patadas.
  static const jugador1 = Controles(
    saltar: LogicalKeyboardKey.keyW,
    izquierda: LogicalKeyboardKey.keyA,
    derecha: LogicalKeyboardKey.keyD,
    agacharse: LogicalKeyboardKey.keyX,
    punoLejos: LogicalKeyboardKey.keyQ,
    punoCerca: LogicalKeyboardKey.keyE,
    patadaLejos: LogicalKeyboardKey.keyZ,
    patadaCerca: LogicalKeyboardKey.keyC,
  );

  /// Jugador 2, a la derecha del teclado:
  /// las flechas para moverse · U O puños · N M patadas.
  static const jugador2 = Controles(
    saltar: LogicalKeyboardKey.arrowUp,
    izquierda: LogicalKeyboardKey.arrowLeft,
    derecha: LogicalKeyboardKey.arrowRight,
    agacharse: LogicalKeyboardKey.arrowDown,
    punoLejos: LogicalKeyboardKey.keyU,
    punoCerca: LogicalKeyboardKey.keyO,
    patadaLejos: LogicalKeyboardKey.keyN,
    patadaCerca: LogicalKeyboardKey.keyM,
  );
}
