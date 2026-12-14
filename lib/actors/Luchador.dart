import 'package:flame/components.dart' hide World;
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'bodies/PiezaB.dart';

/// Un luchador: las 10 piezas de su cuerpo colocadas de pie.
///
/// Solo hay 6 dibujos: brazo, antebrazo, muslo y pierna se usan dos veces,
/// una para el lado que vemos ("Cerca") y otra para el de detras ("Lejos").
class Luchador extends Component with HasGameRef<Forge2DGame>,KeyboardHandler{
  /// Los dibujos estan en pixeles y el mundo en metros: con 0.0015 m por
  /// pixel el luchador montado mide unos 1.78 m.
  static const double metrosPorPixel = 0.0015;

  /// Altura del centro del torso sobre el suelo cuando esta de pie, en metros.
  static const double alturaTorso = 1.16;

  // Tamaño de cada dibujo, en pixeles.
  static final Vector2 _pxCabeza = Vector2(230, 306);
  static final Vector2 _pxTorso = Vector2(261, 365);
  static final Vector2 _pxBrazo = Vector2(119, 345);
  static final Vector2 _pxAntebrazo = Vector2(140, 370);
  static final Vector2 _pxMuslo = Vector2(153, 394);
  static final Vector2 _pxPierna = Vector2(210, 385);

  // ANCLAS: el punto de cada pieza por el que se une a otra (el centro de su
  // extremo redondeado). Estan medidas sobre el dibujo, en pixeles desde su
  // esquina de arriba a la izquierda, y [_ancla] las pasa a metros desde el
  // CENTRO de la pieza, que es como las quiere Forge2D.
  static final Vector2 cabezaCuello = _ancla(_pxCabeza, 112, 280);
  static final Vector2 torsoCuello = _ancla(_pxTorso, 170, 45);
  static final Vector2 torsoHombroCerca = _ancla(_pxTorso, 45, 90);
  static final Vector2 torsoHombroLejos = _ancla(_pxTorso, 232, 85);
  static final Vector2 torsoCaderaCerca = _ancla(_pxTorso, 75, 320);
  static final Vector2 torsoCaderaLejos = _ancla(_pxTorso, 212, 315);
  static final Vector2 brazoHombro = _ancla(_pxBrazo, 65, 60);
  static final Vector2 brazoCodo = _ancla(_pxBrazo, 65, 305);
  static final Vector2 antebrazoCodo = _ancla(_pxAntebrazo, 60, 45);
  static final Vector2 musloCadera = _ancla(_pxMuslo, 75, 55);
  static final Vector2 musloRodilla = _ancla(_pxMuslo, 75, 355);
  static final Vector2 piernaRodilla = _ancla(_pxPierna, 65, 50);

  /// Punto del suelo sobre el que se planta el luchador.
  final Vector2 posicion;

  /// Grupo de colision (negativo): las piezas de un mismo luchador no chocan
  /// entre si. Cada luchador tiene que llevar un numero distinto.
  final int grupo;

  late final PiezaB torso, cabeza;
  late final PiezaB brazoCerca, antebrazoCerca, musloCerca, piernaCerca;
  late final PiezaB brazoLejos, antebrazoLejos, musloLejos, piernaLejos;

  /// Velocidad al andar, en metros por segundo.
  static const double velocidadAndar = 2.5;

  /// Velocidad con la que despega al saltar, en metros por segundo.
  /// Con gravedad 10 sube v*v/20 metros: con 5 son 1.25 m.
  static const double velocidadSalto = 5;

  /// Hacia donde quiere ir: -1 izquierda, 0 quieto, 1 derecha.
  double direccion = 0;

  Luchador({required this.posicion, required this.grupo});

  @override
  Future<void> onLoad() async {
    // El torso es la pieza de la que cuelgan todas las demas.
    final pTorso = posicion - Vector2(0, alturaTorso);
    torso = _pieza('torso', _pxTorso, pTorso);
    torso.bodyDef?.fixedRotation=true;

    // Cada pieza se coloca haciendo coincidir su ancla con la de su "padre".
    cabeza = _pieza(
      'cabeza',
      _pxCabeza,
      _colgar(pTorso, torsoCuello, cabezaCuello),
    );

    final pBrazoCerca = _colgar(pTorso, torsoHombroCerca, brazoHombro);
    brazoCerca = _pieza('brazo', _pxBrazo, pBrazoCerca);
    antebrazoCerca = _pieza(
      'antebrazo',
      _pxAntebrazo,
      _colgar(pBrazoCerca, brazoCodo, antebrazoCodo),
    );

    final pBrazoLejos = _colgar(pTorso, torsoHombroLejos, brazoHombro);
    brazoLejos = _pieza('brazo', _pxBrazo, pBrazoLejos);
    antebrazoLejos = _pieza(
      'antebrazo',
      _pxAntebrazo,
      _colgar(pBrazoLejos, brazoCodo, antebrazoCodo),
    );

    final pMusloCerca = _colgar(pTorso, torsoCaderaCerca, musloCadera);
    musloCerca = _pieza('muslo', _pxMuslo, pMusloCerca);
    piernaCerca = _pieza(
      'pierna',
      _pxPierna,
      _colgar(pMusloCerca, musloRodilla, piernaRodilla),
    );

    final pMusloLejos = _colgar(pTorso, torsoCaderaLejos, musloCadera);
    musloLejos = _pieza('muslo', _pxMuslo, pMusloLejos);
    piernaLejos = _pieza(
      'pierna',
      _pxPierna,
      _colgar(pMusloLejos, musloRodilla, piernaRodilla),
    );

    // ORDEN DE DIBUJO: se añaden de la mas lejana a la mas cercana, y la
    // prioridad (su posicion en la lista) hace que se pinten en ese orden.
    final deAtrasADelante = [
      brazoLejos,
      antebrazoLejos,
      piernaLejos,
      musloLejos,
      cabeza, // detras del torso: asi no se ve el corte del cuello
      piernaCerca,
      musloCerca,
      torso,
      brazoCerca,
      antebrazoCerca,
    ];
    for (var i = 0; i < deAtrasADelante.length; i++) {
      deAtrasADelante[i].priority = i;
    }
    addAll(deAtrasADelante);

    // TODO (clase): aqui van los joints que unen las piezas por sus anclas.
    // Sin ellos, cada pieza cae por su cuenta y el luchador se desmonta.ç
    // Esperamos a que TODAS las piezas esten cargadas (y sus cuerpos creados).
    await Future.wait(deAtrasADelante.map((pieza) => pieza.loaded));

    //CONECTO PUNTO CONEXION CABEZA (CABEZACUELLO) CON PUNTO CONEXION TORSO (TORSOCUELLO).
    // Los dos ultimos numeros son los LIMITES del giro, en radianes
    // (3.14 = media vuelta). 0 es la pose de pie; un angulo NEGATIVO lleva
    // la pieza hacia delante (a la derecha, hacia donde mira el luchador).
    // Cuello: cabecea un poco hacia los dos lados.
    _unir(torso, torsoCuello, cabeza, cabezaCuello, -0.4, 0.4);
    // Hombros: el brazo sube mucho por delante y poco por detras.
    _unir(torso, torsoHombroCerca, brazoCerca, brazoHombro, -3.0, 1.0);
    _unir(torso, torsoHombroLejos, brazoLejos, brazoHombro, -3.0, 1.0);
    // Caderas: el muslo sube por delante (patada) y poco por detras.
    _unir(torso, torsoCaderaCerca, musloCerca, musloCadera, -1.6, 0.6);
    _unir(torso, torsoCaderaLejos, musloLejos, musloCadera, -1.6, 0.6);
    // Codos: solo doblan hacia delante.
    _unir(brazoCerca, brazoCodo, antebrazoCerca, antebrazoCodo, -2.4, 0);
    _unir(brazoLejos, brazoCodo, antebrazoLejos, antebrazoCodo, -2.4, 0);
    // Rodillas: solo doblan hacia atras.
    _unir(musloCerca, musloRodilla, piernaCerca, piernaRodilla, 0, 3.14);
    _unir(musloLejos, musloRodilla, piernaLejos, piernaRodilla, 0, 3.14);
  } 

  PiezaB _pieza(String nombre, Vector2 tamanoPx, Vector2 centro) {
    return PiezaB(nombre, tamanoPx * metrosPorPixel, centro, grupo: grupo);
  }

  /// Centro de una pieza hija para que su ancla caiga justo sobre la del padre.
  static Vector2 _colgar(
    Vector2 centroPadre,
    Vector2 anclaPadre,
    Vector2 anclaHija,
  ) {
    return centroPadre + anclaPadre - anclaHija;
  }

  /// Pasa un punto del dibujo (pixeles desde la esquina) a metros desde el
  /// centro de la pieza.
  static Vector2 _ancla(Vector2 tamanoPx, double x, double y) {
    return (Vector2(x, y) - tamanoPx / 2) * metrosPorPixel;
  }

  void _unir(
      PiezaB a, Vector2 anclaA,
      PiezaB b, Vector2 anclaB,
      double minimo, double maximo,
      ) {
    gameRef.world.physicsWorld.createRevoluteJoint(
      RevoluteJointDef(
        bodyA: a.body,
        bodyB: b.body,
        localAnchorA: anclaA,
        localAnchorB: anclaB,
        enableLimit: true,
        lowerAngle: minimo,
        upperAngle: maximo,
        // MUELLE: tira de la articulacion para que vuelva a su pose.
        enableSpring: true,
        hertz: 8, // rigidez: mas alto = mas tieso
        dampingRatio: 0.7, // amortiguacion: que no se quede rebotando
        targetAngle: 0, // 0 = la pose en que se crearon las piezas (de pie)
      ),
    );
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    // Miramos que teclas estan pulsadas AHORA, no cual se acaba de pulsar:
    // asi funciona bien al mantenerla y al soltarla.
    direccion = 0;
    if (keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
      direccion = -1;
    }
    if (keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
      direccion = 1;
    }

    // El salto solo al PULSAR la tecla (KeyDownEvent), no mientras se
    // mantiene: si no, saltaria una y otra vez.
    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.arrowUp ||
            event.logicalKey == LogicalKeyboardKey.space)) {
      saltar();
    }
    return true; // true = que la tecla llegue tambien a otros componentes
  }

  /// Esta en el suelo si el torso no esta mas alto que cuando esta de pie
  /// (con 10 cm de margen). Recuerda: hacia arriba la `y` es mas pequeña.
  bool get enElSuelo {
    final yDePie = posicion.y - alturaTorso;
    return torso.body.position.y > yDePie - 0.1;
  }

  void saltar() {
    // Sin cuerpos todavia, o ya en el aire: no se salta.
    if (!isLoaded || !enElSuelo) {
      return;
    }

    // Damos la velocidad hacia arriba a TODAS las piezas: si solo saltara el
    // torso, tendria que arrastrar a las demas y apenas se levantaria.
    for (final pieza in children.whereType<PiezaB>()) {
      final velocidad = pieza.body.linearVelocity;
      pieza.body.linearVelocity = Vector2(velocidad.x, -velocidadSalto);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Hasta que termina onLoad el torso todavia no tiene cuerpo.
    if (!isLoaded) {
      return;
    }

    // Solo cambiamos la velocidad en X. La Y la dejamos como esta,
    // para que la gravedad siga funcionando.
    final velocidad = torso.body.linearVelocity;
    torso.body.linearVelocity = Vector2(direccion * velocidadAndar, velocidad.y);
  }
}
