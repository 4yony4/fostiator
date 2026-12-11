# Fostiator

Juego de lucha 2D (tipo arcade, con personajes de trapo articulados) hecho con
**Flutter + Flame + Forge2D**. Es un **proyecto de clase**: el profesor (el
usuario) lo construye paso a paso con sus alumnos.

## ⛔ No adelantarse a la clase

El profesor enseña en directo los cuerpos del luchador, los **joints** y el
movimiento. No se implementa nada de eso —ni "para dejarlo preparado"— salvo
que lo pida expresamente. Si una tarea lo necesita, se para y se pregunta.
El codigo tiene que poder leerlo un alumno: simple, sin abstracciones de mas,
con comentarios en español que expliquen el porque.

## Versiones (son `-dev`: la API NO es la que recuerdas)

- `flame ^2.0.0-dev.1`, `flame_forge2d ^0.21.0-dev.1` (Forge2D 0.15, Box2D v3).
- Antes de usar una API, **leela en el codigo fuente**:
  `~/.pub-cache/hosted/pub.dev/flame-2.0.0-dev.1/` y `flame_forge2d-0.21.0-dev.1/`.
- Ya comprobado:
  - Formas: `ShapeSpec(Circle/Segment/Polygon.box(...), ShapeDef(material: SurfaceMaterial(friction:, restitution:)))`; en un `BodyComponent` se asignan `shapeSpecs` y `bodyDef`, o se sobreescribe `createBody()`.
  - El juego se alcanza con `gameRef` (no existe `game`).
  - Las rutas de imagen van **completas**: `loadSprite('assets/images/luchador/cabeza.png')`. Con la ruta corta el juego arranca en negro y el error solo sale en el log.
  - `super.onLoad()` hay que esperarlo antes de crear cuerpos.

## Mundo y escala

- La pantalla mide siempre **5 m de alto** (`FostiatorGame.altoVisible`); la camara esta centrada en (0,0), `y` positiva hacia abajo: de -2.5 a 2.5.
- Se pisa en `y = 1.8` (`FostiatorGame.ySuelo`). Gravedad `(0, 10)`.
- Un luchador mide ~1.8 m. Cuerpos entre 0.1 y 10 m.

## Organizacion (la misma que usa el profesor en sus otros juegos)

- `lib/games/` el juego · `lib/objects/` escenario (Suelo, Wall, Fondo) ·
  `lib/actors/bodies/XxxB.dart` cuerpos fisicos · `lib/actors/textures/XxxT.dart` sprites.
- Ficheros de clase en PascalCase (`Suelo.dart`): el aviso `file_names` del
  analizador es esperado. Prefijos de variable del profesor: `sLado`, `blCargado`.
- `assets/images/escenario/` y `assets/images/luchador/` (ya declaradas en `pubspec.yaml`).
- `arte/prompts.md` procedencia y prompts de cada imagen · `arte/originales/` originales.
- `tool/texturas.py` quita el verde croma y separa piezas · `tool/captura.sh` captura la ventana del juego.

## Comprobar un cambio

1. `flutter analyze` sin errores (solo los 3 `file_names`).
2. `flutter run -d macos`, y mirar el log: una excepcion al cargar NO detiene el juego.
3. `tool/captura.sh salida.png` y **mirar la imagen**. Nunca capturar la pantalla entera.

No se hace `git commit` si el usuario no lo pide.
