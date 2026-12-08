# ESPECTRO  Indicador de detalle fino (posible ampliacion desde un original mas pequeno)
#
#  - Calcula, sobre la luminancia de cada imagen, la energia del espectro de
#    Fourier en la banda alta de frecuencias (0,70-0,95 de Nyquist) respecto a
#    la banda media (0,30-0,50), en dB
#  - Cuanto mas negativo es el valor, menos detalle fino tiene la imagen; un
#    valor muy negativo indica que pudo ampliarse desde un original mas pequeno
#  - Se uso para comparar las colecciones CALTECH y NRC del banco de imagenes
#    y elegir solo imagenes de NRC
#
# Uso:
#  python espectro.py <imagen1.bmp> [<imagen2.bmp> ...]
# Nota:
#  Programa auxiliar para la seleccion de imagenes, preparado con ayuda del
#  asistente de IA Claude.

import sys, glob, os
import numpy as np
from PIL import Image

def ratio(p):
    rgb = np.asarray(Image.open(p).convert('RGB')).astype(float)
    Y = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    h, w = Y.shape
    Y = Y - Y.mean()
    win = np.outer(np.hanning(h), np.hanning(w))
    P = np.abs(np.fft.fftshift(np.fft.fft2(Y * win))) ** 2
    fy = np.fft.fftshift(np.fft.fftfreq(h)); fx = np.fft.fftshift(np.fft.fftfreq(w))
    r = np.sqrt(fy[:, None] ** 2 + fx[None, :] ** 2) / 0.5   # 1 = Nyquist
    mid = P[(r > 0.30) & (r < 0.50)].mean()
    top = P[(r > 0.70) & (r < 0.95)].mean()
    return 10 * np.log10(top / mid)      # dB: cuanto mas negativo, menos detalle fino

if __name__ == '__main__':
    for p in sys.argv[1:]:
        for f in sorted(glob.glob(p)):
            print(os.path.basename(f), round(ratio(f), 1))
