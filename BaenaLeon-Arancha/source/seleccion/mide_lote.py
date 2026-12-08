# MIDE_LOTE  Medidas de la muestra de imagenes del banco RGB-BMP Steganalysis Dataset
#
#  - Recorre los BMP de las carpetas muestra_* (muestra sistematica: 1 de cada 10
#    imagenes de las colecciones CALTECH y NRC, 300 en total)
#  - Calcula para cada imagen las medidas usadas para filtrarlas segun el Anexo A
#    del guion: entropia de la luminancia, varianza de los coeficientes AC de la
#    DCT 8x8, porcentaje de bloques lisos, numero de colores, huecos del
#    histograma (contorneado), huella de bloques en las fronteras 8x8 (posible
#    JPEG previo), saturacion media y tono dominante
#  - Guarda una fila por imagen en un CSV
#
# Uso:
#  python mide_lote.py <carpeta_con_muestra_*> <salida.csv>
# Nota:
#  Programa auxiliar para la seleccion de imagenes, preparado con ayuda del
#  asistente de IA Claude. Los valores definitivos de varAC y H(Y) del estudio
#  se recalcularon despues en MATLAB (medidas.m) con las funciones de la libreria.

import sys, os, glob, csv
import numpy as np
from PIL import Image
from scipy.fft import dctn

rows = []
files = sorted(glob.glob(os.path.join(sys.argv[1], 'muestra_*', '*.bmp')))
uv = np.add.outer(np.arange(8), np.arange(8)).ravel()[1:]   # u+v de los 63 AC
hi = uv >= 10                                             # frecuencias altas

for p in files:
    rgb = np.asarray(Image.open(p).convert('RGB')).astype(np.int64)
    R, G, B = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    Yf = 0.299 * R + 0.587 * G + 0.114 * B
    Y8 = np.clip(np.round(Yf), 0, 255).astype(np.int64)
    pr = np.bincount(Y8.ravel(), minlength=256) / Y8.size
    pr = pr[pr > 0]
    H = -(pr * np.log2(pr)).sum()
    Yb = (Yf - 128).reshape(64, 8, 64, 8).transpose(0, 2, 1, 3)
    flat = (Yb.std(axis=(2, 3)) < 2).mean() * 100
    C = dctn(Yb, axes=(2, 3), norm='ortho').reshape(64, 64, 64)[..., 1:]
    varac = C.var()
    e = (C ** 2).mean(axis=(0, 1))
    hifrac = e[hi].sum() / e.sum() * 100
    ncol = len(np.unique(rgb.reshape(-1, 3) @ np.array([65536, 256, 1])))
    gaps = []
    for c in (R, G, B):
        hs = np.bincount(c.ravel(), minlength=256); nz = np.nonzero(hs)[0]
        gaps.append(int((hs[nz.min():nz.max() + 1] == 0).sum()))
    blk = []
    for ax in (1, 0):
        d = np.abs(np.diff(Yf, axis=ax)).mean(axis=1 - ax); i = np.arange(len(d))
        r = [d[i % 8 == ph].mean() / d[i % 8 != ph].mean() for ph in range(8)]
        blk.append(r[7])            # frontera entre bloques 8x8 (col 7|8)
    # saturacion media (HSV) y tono dominante
    hsv = np.asarray(Image.open(p).convert('RGB').convert('HSV')).astype(float)
    sat = hsv[..., 1].mean() / 255 * 100
    hue = hsv[..., 0][hsv[..., 1] > 60]
    hue_dom = int(np.bincount((hue / 256 * 12).astype(int), minlength=12).argmax()) if hue.size > 500 else -1
    rows.append(dict(nombre=os.path.basename(p), parte='C' if os.path.basename(p).startswith('C') else 'NB',
                     H=round(H, 3), varAC=round(varac, 1), liso=round(flat, 1), hifrac=round(hifrac, 2),
                     colores=ncol, huecos=max(gaps), blkH=round(blk[0], 3), blkV=round(blk[1], 3),
                     sat=round(sat, 1), tono=hue_dom))

with open(sys.argv[2], 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
print(len(rows), 'filas')
