#!/usr/bin/env python3
"""Capas animadas del escenario 1: llamas de las antorchas y ojos de los leones.

  python3 tool/fuegos_ojos.py

Todo por procedimiento (numpy + Pillow + scipy + opencv), sin imagenes generadas.
Escribe en assets/images/escenario/:

  templo.png   el templo SIN las llamas pintadas (se borran con inpaint; el
               original con llamas queda en arte/originales/templo_con_llamas.png)
  fuegos.png   hoja horizontal de 8 fotogramas de 883x500 (llamas + resplandor)
  ojos.png     hoja horizontal de 8 fotogramas de 883x500 (brillo rojo)

Los fotogramas tienen la geometria del templo (1766x1000) a media resolucion,
asi que se dibujan encima de templo.png con el mismo parallax.
"""
import os
import shutil

import cv2
import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ESC = os.path.join(RAIZ, "assets/images/escenario")
COPIA = os.path.join(RAIZ, "arte/originales/templo_con_llamas.png")

ANCHO, ALTO = 1766, 1000  # lienzo del templo
N = 8                     # fotogramas por hoja

# Posiciones en el lienzo de 1766x1000 (medidas mirando templo.png)
LLAMAS = [(609.5, 604.0), (1151.5, 604.0)]  # centro de la base de cada llama
OJOS = [  # (x, y, inclinacion en grados)
    (399.5, 473.2, 18), (436.4, 474.0, -22),     # leon izquierdo
    (1327.5, 473.2, 22), (1366.4, 472.6, -18),   # leon derecho
]


# ---------------------------------------------------------------- utilidades
def ruido_tile(rng, alto, ancho, celda):
    """Ruido suave 0..1 que se repite sin costura en vertical."""
    gy, gx = max(2, round(alto / celda)), max(2, round(ancho / celda)) + 1
    g = rng.random((gy, gx))
    r = ndimage.zoom(g, (alto / gy, ancho / gx), order=3, mode="grid-wrap", grid_mode=True)
    r = r[:alto, :ancho]
    return (r - r.min()) / (r.max() - r.min())


def rampa(i, paradas):
    """Interpola un color segun la intensidad i (0..1)."""
    xs = [p[0] for p in paradas]
    return np.dstack([np.interp(i, xs, [p[1][c] for p in paradas]) for c in range(3)])


def sobre(dst, rgb, a):
    """Compone (rgb, a) encima de dst; dst es RGBA premultiplicado en float."""
    a = a[..., None]
    dst[..., :3] = rgb * a + dst[..., :3] * (1 - a)
    dst[..., 3:] = a + dst[..., 3:] * (1 - a)


def a_media(pm):
    """Premultiplicado 1766x1000 -> RGBA normal 883x500 (media de 2x2)."""
    h, w = pm.shape[:2]
    m = pm.reshape(h // 2, 2, w // 2, 2, 4).mean(axis=(1, 3))
    a = m[..., 3:]
    rgb = np.where(a > 1e-4, m[..., :3] / np.maximum(a, 1e-4), 0)
    out = np.dstack([np.clip(rgb, 0, 255), np.clip(a * 255, 0, 255)])
    return Image.fromarray(np.round(out).astype(np.uint8), "RGBA")


def hoja(fotogramas, ruta):
    w, h = fotogramas[0].size
    im = Image.new("RGBA", (w * len(fotogramas), h), (0, 0, 0, 0))
    for i, f in enumerate(fotogramas):
        im.paste(f, (i * w, 0))
    im.save(ruta, optimize=True)
    return im


# ------------------------------------------------- templo sin llamas pintadas
def limpiar_templo():
    ruta = os.path.join(ESC, "templo.png")
    if not os.path.exists(COPIA):
        shutil.copy(ruta, COPIA)  # la copia es siempre el templo CON llamas
    a = np.asarray(Image.open(COPIA).convert("RGBA")).copy()
    rgb = a[..., :3].astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mascara = np.zeros(a.shape[:2], bool)
    for cx, yb in LLAMAS:
        # mascara con forma de lagrima que cubre toda la llama pintada (con
        # su punta fina), menos los barrotes oscuros del brasero
        yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]].astype(np.float32)
        v = (yb + 1 - yy) / 96.0
        medio = 5 + 17 * np.clip(1 - v, 0, 1) ** 0.9
        m = (v >= 0) & (v <= 1) & (np.abs(xx - cx) < medio)
        lum = rgb.mean(axis=2)
        m &= ~((lum < 110) & (yy > yb - 12))
        mascara |= m
    bgr = cv2.cvtColor(a[..., :3], cv2.COLOR_RGB2BGR)
    lim = cv2.inpaint(bgr, mascara.astype(np.uint8) * 255, 6, cv2.INPAINT_TELEA)
    lim = cv2.cvtColor(lim, cv2.COLOR_BGR2RGB).astype(np.float32)
    # El inpaint solo da el color de fondo (liso). El relieve de la piedra se
    # copia de la misma columna del pilar, DY px mas arriba, donde no hay llama:
    # asi siguen las aristas verticales del sillar y del panel tallado.
    DY = 92
    detalle = rgb - ndimage.gaussian_filter(rgb, (5, 5, 0))
    detalle = np.roll(detalle, DY, axis=0)
    suave = ndimage.gaussian_filter(mascara.astype(np.float32), 1.5)[..., None]
    lim = np.clip(lim + detalle, 0, 255)
    a[..., :3] = np.round(rgb * (1 - suave) + lim * suave).astype(np.uint8)
    Image.fromarray(a, "RGBA").save(ruta, optimize=True)
    return Image.open(COPIA).convert("RGBA")


# -------------------------------------------------------------------- llamas
RAMPA_FUEGO = [
    (0.00, (150, 20, 10)),
    (0.22, (205, 45, 8)),
    (0.42, (245, 105, 10)),
    (0.60, (255, 165, 25)),
    (0.78, (255, 222, 90)),
    (1.00, (255, 250, 215)),
]


def llama(pm, t, cx, yb, semilla, original):
    """Pinta una llama (y su resplandor) en el fotograma de tiempo t (0..1)."""
    rng = np.random.default_rng(semilla)
    RX, H = 60, 120            # caja de trabajo alrededor de la llama
    x0, y0 = int(cx) - RX, int(yb) - H
    yy, xx = np.mgrid[y0:y0 + H + 8, x0:x0 + 2 * RX].astype(np.float32)
    alto_caja, ancho_caja = yy.shape

    # Ruido que sube: dos octavas que se repiten cada P px en vertical. En una
    # vuelta la gruesa sube 1 periodo y la fina 2, asi el bucle cierra justo.
    P = 96
    grueso = ruido_tile(rng, P, ancho_caja, 15)
    fino = ruido_tile(rng, P, ancho_caja, 7)
    vaiven = ruido_tile(rng, P, 4, 30)[:, 0]

    def muestra(tex, vueltas):
        f = (yy - y0 + vueltas * P * t) % P
        f0 = np.floor(f).astype(int) % P
        f1 = (f0 + 1) % P
        w = f - np.floor(f)
        c = (xx - x0).astype(int)
        return tex[f0, c] * (1 - w) + tex[f1, c] * w

    n1, n2 = muestra(grueso, 1), muestra(fino, 2)
    v = (yb - yy) / 78.0                      # 0 en la base, 1 en la punta
    vc = np.clip(v, 0, 1.6)
    # vaiven lateral: mas cuanto mas arriba
    fase = ((yy - y0 + P * t) % P).astype(int)
    lado = (vaiven[fase] - 0.5) * 2 + 0.35 * np.sin(2 * np.pi * (t + semilla * 0.37))
    u = (xx - cx - lado * 9.0 * vc ** 1.3 - (n1 - 0.5) * 14.0 * vc) / 19.0
    # cuerpo de lagrima: ancho abajo, afilado arriba
    ancho = np.clip(1.0 - 0.72 * vc ** 0.85, 0.05, 1)
    cuerpo = 1.0 - (np.abs(u) / ancho) ** 1.7
    cuerpo = cuerpo * np.clip(1.25 - vc, 0, 1) ** 0.6
    i = cuerpo * 1.05 - (0.30 + 0.95 * vc) * (0.55 * n1 + 0.45 * n2) + 0.20
    i = np.where(v < 0, i - 0.0, i)
    i = np.clip(i, 0, 1)

    alfa = np.clip((i - 0.10) / 0.16, 0, 1)
    alfa = alfa * alfa * (3 - 2 * alfa)
    color = rampa(i, RAMPA_FUEGO)

    # la llama sale de DENTRO del brasero: se corta bajo el borde y detras de
    # los barrotes oscuros que sobresalen (se leen del templo original)
    alfa *= np.clip((yb + 1.5 - yy) / 2.5, 0, 1)
    o = np.asarray(original.crop((x0, y0, x0 + ancho_caja, y0 + alto_caja)))
    lum = o[..., :3].astype(np.float32).mean(axis=2)
    barrote = (lum < 95) & (yy > yb - 11)
    barrote = ndimage.gaussian_filter(barrote.astype(np.float32), 0.7)
    alfa *= 1 - np.clip(barrote * 1.4, 0, 1)

    # resplandor calido, suave y redondo, que respira con la llama
    pulso = 0.82 + 0.18 * np.sin(2 * np.pi * (t + semilla * 0.21)) \
        + 0.07 * np.sin(4 * np.pi * (t + semilla * 0.5))
    GR = 150
    gy, gx = np.mgrid[int(yb) - 40 - GR:int(yb) - 40 + GR,
                      int(cx) - GR:int(cx) + GR].astype(np.float32)
    d2 = ((gx - cx) / 62.0) ** 2 + ((gy - (yb - 34)) / 70.0) ** 2
    borde = np.clip(1 - np.sqrt(d2) / 2.3, 0, 1)   # llega a 0 antes de la caja
    ga = 0.30 * pulso * np.exp(-d2 * 1.1) * borde
    zona = pm[int(yb) - 40 - GR:int(yb) - 40 + GR, int(cx) - GR:int(cx) + GR]
    sobre(zona, np.array([255, 150, 45], np.float32), ga)

    zona = pm[y0:y0 + alto_caja, x0:x0 + ancho_caja]
    # aureola naranja pegada a la llama, para que no quede recortada
    aura = ndimage.gaussian_filter(alfa, 3.0) * 0.45
    sobre(zona, np.array([255, 120, 20], np.float32), aura)
    sobre(zona, color, alfa)

    # chispas: suben y se apagan; nacen y mueren con alfa 0, asi que el bucle cierra
    for k in range(3):
        fase_k = (t + rng.random()) % 1.0
        sx = cx + (rng.random() - 0.5) * 16 + 7 * np.sin(2 * np.pi * fase_k + k)
        sy = yb - 48 - 70 * fase_k
        sa = np.sin(np.pi * fase_k) ** 1.5 * 0.9
        d = (xx - sx) ** 2 + (yy - sy) ** 2
        sobre(zona, np.array([255, 200, 90], np.float32), sa * np.exp(-d / 1.6))


def hoja_fuegos(original):
    fot = []
    for k in range(N):
        pm = np.zeros((ALTO, ANCHO, 4), np.float32)
        for j, (cx, yb) in enumerate(LLAMAS):
            # la segunda antorcha va desfasada media vuelta y con otra semilla
            llama(pm, (k / N + 0.5 * j) % 1.0, cx, yb, 11 + 5 * j, original)
        fot.append(a_media(pm))
    return fot


# ---------------------------------------------------------------------- ojos
def hoja_ojos():
    fot = []
    yy, xx = np.mgrid[0:ALTO, 0:ANCHO].astype(np.float32)
    for k in range(N):
        # pulso suave: tenue en el fotograma 0, maximo en el 4, y vuelta
        p = 0.5 - 0.5 * np.cos(2 * np.pi * k / N)
        fuerza = 0.30 + 0.70 * p
        pm = np.zeros((ALTO, ANCHO, 4), np.float32)
        for ex, ey, ang in OJOS:
            x0, x1, y0, y1 = int(ex) - 40, int(ex) + 40, int(ey) - 40, int(ey) + 40
            X, Y = xx[y0:y1, x0:x1] - ex, yy[y0:y1, x0:x1] - ey
            c, s = np.cos(np.radians(ang)), np.sin(np.radians(ang))
            a, b = X * c + Y * s, -X * s + Y * c        # ejes del ojo rasgado
            r2 = X * X + Y * Y
            zona = pm[y0:y1, x0:x1]
            # halo ancho y difuso (llega a 0 antes del borde de la caja)
            borde = np.clip(1 - np.sqrt(r2) / 36.0, 0, 1)
            halo = (0.10 + 0.34 * p) * np.exp(-r2 / (2 * (9 + 5 * p) ** 2)) * borde
            sobre(zona, np.array([255, 20, 10], np.float32), halo)
            # halo corto e intenso
            cerca = (0.35 + 0.45 * p) * np.exp(-((a / 6.5) ** 2 + (b / 4.2) ** 2))
            sobre(zona, np.array([255, 30, 14], np.float32), cerca)
            # nucleo rojo vivo, con forma de almendra
            d = (a / 4.4) ** 2 + (b / 2.5) ** 2
            nucleo = np.clip((1.0 - d) / 0.45, 0, 1) * fuerza
            sobre(zona, np.array([255, 38, 18], np.float32), nucleo)
            # centro incandescente, solo cuando brilla fuerte
            d = (a / 2.2) ** 2 + (b / 1.3) ** 2
            centro = np.clip((1.0 - d) / 0.6, 0, 1) * (0.25 + 0.75 * p)
            sobre(zona, np.array([255, 170, 120], np.float32), centro)
        fot.append(a_media(pm))
    return fot


if __name__ == "__main__":
    original = limpiar_templo()
    f = hoja(hoja_fuegos(original), os.path.join(ESC, "fuegos.png"))
    o = hoja(hoja_ojos(), os.path.join(ESC, "ojos.png"))
    print("fuegos.png", f.size, "| ojos.png", o.size)
