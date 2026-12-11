#!/usr/bin/env python3
"""Utilidades para las texturas generadas sobre verde croma (#00FF00).

  python3 tool/texturas.py croma  entrada.png salida.png
      Quita el fondo verde (alfa suave, sin halo verde).

  python3 tool/texturas.py piezas hoja.png carpeta nombre1 nombre2 ...
      Quita el verde y separa la hoja en piezas sueltas (una por nombre),
      ordenadas por filas de arriba abajo y, en cada fila, de izquierda a
      derecha. Todas las piezas conservan la escala de la hoja.
      Opcional: --filas N (por defecto 2).

Necesita: pillow, numpy, scipy.
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage


def croma(img):
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    verde = g - np.maximum(r, b)
    alfa = np.clip(1.0 - (verde - 25.0) / 70.0, 0, 1)
    g2 = np.minimum(g, np.maximum(r, b))  # quita el reflejo verde
    return Image.fromarray(np.dstack([r, g2, b, alfa * 255]).astype(np.uint8), "RGBA")


def piezas(hoja, carpeta, nombres, filas=2):
    os.makedirs(carpeta, exist_ok=True)
    arr = np.asarray(hoja).copy()
    opaco = arr[..., 3] > 40
    etiquetas, n = ndimage.label(ndimage.binary_dilation(opaco, iterations=3))
    if n < len(nombres):
        sys.exit(f"Solo hay {n} piezas separadas y se pidieron {len(nombres)}")
    areas = ndimage.sum(opaco, etiquetas, range(1, n + 1))
    cajas = []
    for e in np.argsort(areas)[-len(nombres):] + 1:
        ys, xs = np.where(etiquetas == e)
        cajas.append((e, xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    cajas.sort(key=lambda c: c[2])
    por_fila = -(-len(cajas) // filas)
    orden = []
    for i in range(0, len(cajas), por_fila):
        orden += sorted(cajas[i:i + por_fila], key=lambda c: c[1])
    for nombre, (e, x0, y0, x1, y1) in zip(nombres, orden):
        p = arr[y0:y1, x0:x1].copy()
        p[etiquetas[y0:y1, x0:x1] != e] = 0
        Image.fromarray(p, "RGBA").save(f"{carpeta}/{nombre}.png", optimize=True)
        print(f"{nombre}.png  {x1 - x0} x {y1 - y0}")


if __name__ == "__main__":
    args = sys.argv[1:]
    filas = 2
    if "--filas" in args:
        i = args.index("--filas")
        filas = int(args[i + 1])
        del args[i:i + 2]
    if len(args) == 3 and args[0] == "croma":
        croma(Image.open(args[1])).save(args[2], optimize=True)
    elif len(args) >= 4 and args[0] == "piezas":
        piezas(croma(Image.open(args[1])), args[2], args[3:], filas)
    else:
        sys.exit(__doc__)
