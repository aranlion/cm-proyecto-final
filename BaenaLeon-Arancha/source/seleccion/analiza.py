# ANALIZA  Medidas de las imagenes de la libreria de la asignatura
#
#  - Calcula las mismas medidas que mide_lote.py (entropia, varAC, bloques lisos,
#    colores, huella de bloques...) para las imagenes Img00-Img22 de la libreria
#  - Se uso en la PRIMERA seleccion de imagenes, que se descarto despues por
#    indicacion del profesor (no usar imagenes de la libreria en el estudio).
#    Se entrega solo para documentar el proceso
#
# Uso:
#  python analiza.py <carpeta_libreria> <carpeta_salida>
# Nota:
#  Programa auxiliar, preparado con ayuda del asistente de IA Claude.

import sys, os, glob
import numpy as np
from PIL import Image
from scipy.fft import dctn

src = sys.argv[1]
out = sys.argv[2]
os.makedirs(out, exist_ok=True)
names = [f"Img{i:02d}.bmp" for i in list(range(0, 11)) + [12, 13, 14, 16, 17, 18, 21, 22]] + ["Img11.bmp", "Img15.bmp"]

def entropy(v):
    h = np.bincount(v.ravel(), minlength=256).astype(float)
    p = h / h.sum()
    p = p[p > 0]
    return -(p * np.log2(p)).sum()

def blockiness(Y):
    # ratio of mean |diff| at column/row positions that are multiples of 8 vs. the rest, for each phase
    dh = np.abs(np.diff(Y, axis=1)).mean(axis=0)  # len n-1, diff between col j and j+1
    dv = np.abs(np.diff(Y, axis=0)).mean(axis=1)
    res = []
    for d in (dh, dv):
        idx = np.arange(len(d))
        ratios = []
        for ph in range(8):
            b = d[(idx % 8) == ph].mean()
            o = d[(idx % 8) != ph].mean()
            ratios.append(b / o)
        res.append(ratios)
    return res

rows = []
for nm in names:
    p = os.path.join(src, nm)
    im = Image.open(p)
    mode = im.mode
    rgb = np.asarray(im.convert("RGB")).astype(np.int32)
    h, w, _ = rgb.shape
    R, G, B = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    Yf = 0.299 * R + 0.587 * G + 0.114 * B
    Y8 = np.clip(np.round(Yf), 0, 255).astype(np.int64)
    HY = entropy(Y8)
    Hrgb = np.mean([entropy(c) for c in (R, G, B)])
    ncol = len(np.unique(rgb.reshape(-1, 3) @ np.array([65536, 256, 1])))
    # 8x8 blocks of Y (crop to multiple of 8)
    hh, ww = h - h % 8, w - w % 8
    Yb = (Yf[:hh, :ww] - 128).reshape(hh // 8, 8, ww // 8, 8).transpose(0, 2, 1, 3)
    stds = Yb.std(axis=(2, 3))
    flat = (stds < 2).mean() * 100
    C = dctn(Yb, axes=(2, 3), norm="ortho")
    ac = C.reshape(C.shape[0], C.shape[1], 64)[..., 1:]
    acvar = ac.var()
    # missing levels inside used range per channel (histogram combing)
    gaps = []
    for c in (R, G, B):
        hst = np.bincount(c.ravel(), minlength=256)
        nz = np.nonzero(hst)[0]
        rng = hst[nz.min():nz.max() + 1]
        gaps.append(int((rng == 0).sum()))
    bh, bv = blockiness(Yf)
    # phase 7 => boundary between col 7 and 8 (aligned to top-left grid)
    rows.append(dict(nm=nm, mode=mode, w=w, h=h, size=os.path.getsize(p), HY=HY, Hrgb=Hrgb, ncol=ncol,
                     flat=flat, acvar=acvar, gaps=gaps, bh7=bh[7], bv7=bv[7],
                     bhmax=int(np.argmax(bh)), bvmax=int(np.argmax(bv)), bhall=bh, bvall=bv))
    th = im.convert("RGB")
    th.thumbnail((400, 400))
    th.save(os.path.join(out, nm.replace(".bmp", ".png")))
    # also a 100% crop of the center for inspecting artifacts
    cy, cx = h // 2, w // 2
    crop = im.convert("RGB").crop((max(0, cx - 80), max(0, cy - 80), min(w, cx + 80), min(h, cy + 80)))
    crop = crop.resize((crop.width * 3, crop.height * 3), Image.NEAREST)
    crop.save(os.path.join(out, nm.replace(".bmp", "_crop.png")))

print(f"{'img':10}{'modo':5}{'WxH':>10}{'H(Y)':>7}{'H(RGB)':>7}{'colores':>9}{'liso%':>7}{'varAC':>9}{'huecos RGB':>14}{'blkH':>6}{'blkV':>6}")
for r in rows:
    print(f"{r['nm']:10}{r['mode']:5}{str(r['w'])+'x'+str(r['h']):>10}{r['HY']:7.3f}{r['Hrgb']:7.3f}{r['ncol']:9d}{r['flat']:7.1f}{r['acvar']:9.1f}{str(r['gaps']):>14}{r['bh7']:6.2f}{r['bv7']:6.2f}  fasemax H={r['bhmax']} V={r['bvmax']}")
