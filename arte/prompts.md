# Procedencia del arte

Todo generado con el MCP `openai`, modelo `gpt-image-2`, a 1536x1024. Los
originales (sobre verde croma) estan en `arte/originales/`; lo que usa el juego
esta en `assets/images/`. `gpt-image-2` no genera transparencia: se pinta sobre
verde `#00FF00` y se recorta con `tool/texturas.py`.

**Estilo comun** (repetir en cada prompt nuevo): *"Stylized hand-painted game
art, dusk lighting with purple shadows and orange highlights"*; para piezas de
personaje, *"stylized hand-painted cartoon game art with clean dark outlines"*.
Nada verde dentro del dibujo.

## Luchador 1 — `originales/luchador.png` (quality high)

> Game asset sprite sheet on a perfectly flat, uniform, pure chroma-key green
> background (#00FF00, no gradient, no shading, no shadows): the SEPARATED body
> parts of one original 2D martial-arts fighter character, for a cut-out ragdoll
> puppet rig. Side view, character facing RIGHT. Stylized hand-painted cartoon
> game art with clean dark outlines. The fighter is an original design: a
> muscular man with a shaved head and a short black topknot, a thick black
> beard, a white scar over his eyebrow, bare chest with a dark tribal tattoo on
> the shoulder, a wide purple cloth sash at the waist, loose burnt-orange
> trousers, golden metal bracers on the forearms and bare feet. Nothing green on
> the character.
>
> Exactly SIX separate pieces, arranged in a tidy grid of 3 columns and 2 rows,
> with wide empty green gaps between all pieces so that none of them touch or
> overlap:
> Top row: (1) HEAD with neck, in profile facing right. (2) TORSO only — chest,
> abdomen and hips with the purple sash, with NO head, NO arms and NO legs
> attached; rounded shoulder and hip ends. (3) UPPER ARM only — shoulder to
> elbow, hanging straight down vertically, rounded ends.
> Bottom row: (4) FOREARM with golden bracer and clenched FIST — elbow to fist,
> hanging straight down vertically, rounded elbow end. (5) THIGH only — hip to
> knee in orange trousers, straight vertical, rounded ends. (6) LOWER LEG with
> bare FOOT — knee to foot, vertical shin with the foot pointing right, rounded
> knee end.
>
> Each piece is drawn once, complete, isolated, with rounded joint ends so
> pieces can overlap at the joints. Consistent proportions and lighting as if
> taken from the same character. No full assembled body, no labels, no numbers,
> no text.

Recorte: `python3 tool/texturas.py piezas arte/originales/luchador.png assets/images/luchador cabeza torso brazo antebrazo muslo pierna`

## Escenario 1 (templo al anochecer)

Las capas del fondo se montan sobre un lienzo de **1000 px de alto** (el alto de
la pantalla); el suelo empieza al 72 % (y = 720). Cada capa se repite a lo ancho.

| Capa | Original | Montaje |
|---|---|---|
| `cielo.jpg` | `cielo.png` (medium) | recorte y 80..637, costura fundida, 2400x1000, luna desplazada a la derecha de la puerta |
| `nubes.png` | `nubes.png` (medium) | croma, 1536x1000; las nubes no tocan los bordes, asi que se repite sola |
| `montanas.png` | `montanas.png` (medium) | croma, espejada (tile sin costura), escala 0.8, base en y = 610 |
| `templo.png` | `templo.png` (high) | croma, recorte y < 992, escala 1.15, base en y = 745 |
| `suelo.jpg` | `suelo.png` (medium) | recorte y 0..600, espejada (3072x600) |

Prompts (todos acaban con el estilo comun y "No characters, no text"):

- **cielo**: *2D fighting game background layer, SKY ONLY: a dramatic dusk sky filling the entire frame, deep indigo at the top blending to magenta and warm orange near the bottom, a large pale full moon slightly left of center, a few faint stars. No ground, no mountains, no buildings, no clouds.*
- **nubes**: *2D game parallax layer asset on a perfectly flat, uniform, pure chroma-key green background (#00FF00): a few soft stylized hand-painted clouds tinted pink, orange and purple by sunset light, scattered across the upper two thirds of the frame. The clouds must NOT touch the left or right edges of the image.*
- **montanas**: *…chroma-key green background: a distant mountain range silhouette in hazy dark purple and blue tones with subtle orange rim light from a sunset, with two tiny far-away pagoda towers on the ridges. The mountains span the full width and sit at the very bottom, occupying only the lower half of the frame.*
- **templo**: *2D fighting game mid-ground layer asset on … chroma-key green background, straight-on side view (orthographic, no perspective): an ancient stone temple courtyard backdrop — a low stone wall running the full width at the bottom, a large ornate temple gate with a curved tiled roof in the center, stone guardian statues and red wooden pillars at the sides, two burning torches on stands with warm orange flames, hanging red banners. Everything rests on the bottom edge of the image; the area above the rooftops is plain flat green. No sky, no floor, no plants, nothing green in the artwork.*
- **suelo**: *Seamless horizontally tileable texture for a 2D fighting game arena floor, straight-on side/front view: the top third is a flat walkable surface of large worn stone slabs with a carved decorative border along the top edge, and below it the front face of the stone platform made of big weathered blocks with moss in the cracks. The texture fills the whole image edge to edge.*

### Animaciones del templo: llamas y ojos (sin imagenes generadas)

Todo por procedimiento con `python3 tool/fuegos_ojos.py` (numpy, Pillow, scipy,
opencv). Se puede volver a lanzar: parte siempre de
`arte/originales/templo_con_llamas.png` (el `templo.png` montado, con sus llamas
pintadas) y reescribe los tres ficheros.

| Fichero | Que es |
|---|---|
| `templo.png` | el mismo 1766x1000, con las dos llamas pintadas **borradas** (el brasero se conserva) |
| `fuegos.png` | hoja horizontal, 8 fotogramas de 883x500 (7064x500): llamas + resplandor + chispas |
| `ojos.png` | hoja horizontal, 8 fotogramas de 883x500 (7064x500): brillo rojo de los 4 ojos |

Los fotogramas son el lienzo del templo a media resolucion (883/500 = 1766/1000):
van encima de `templo.png` con el mismo `fill`, `alignment` y `repeat`.

Posiciones medidas en el lienzo de 1766x1000:

- Base de las llamas (centro del borde del brasero): (609.5, 604) y (1151.5, 604).
  La llama sube hasta y ≈ 510; el resplandor ocupa x ± 150, y 414..714.
- Ojos: leon izquierdo (399.5, 473.2) y (436.4, 474.0); leon derecho
  (1327.5, 473.2) y (1366.4, 472.6).

Como esta hecho:

- **Borrado de la llama pintada**: mascara con forma de lagrima (sin los barrotes
  oscuros), `cv2.inpaint` (Telea) para el color de fondo, y encima el relieve de
  la piedra copiado de la misma columna del pilar 92 px mas arriba (paso alto).
- **Llama**: cuerpo de lagrima menos dos octavas de ruido que suben. El ruido se
  repite cada 96 px en vertical y en una vuelta sube 1 y 2 periodos, asi que el
  fotograma 8 seria identico al 0 (bucle sin salto). Rampa de color rojo oscuro →
  naranja → amarillo → casi blanco. Se corta bajo el borde del brasero y detras
  de sus barrotes. La antorcha derecha va desfasada media vuelta y con otra semilla.
- **Ojos**: almendra roja + centro incandescente + dos halos; intensidad
  `0.5 - 0.5·cos(2πk/8)`: minimo en el fotograma 0, maximo en el 4.
- Se pinta a 1766x1000 en alfa premultiplicado y se reduce a la mitad con media
  de 2x2 (sin halos oscuros).

Velocidad recomendada: `fuegos` 0.09 s por fotograma, `ojos` 0.20 s.
Maquetas: `arte/maquetas/templo_animado_<ancho>_f<fotograma>.png`.
