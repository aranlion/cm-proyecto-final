# Compresión de imágenes basada en DCT: estudio experimental

Proyecto final de **Compresión Multimedia**.
Grado en Ingeniería Informática, Universidad de Murcia. Curso 2026/2027

Autora: **Arancha Baena León**

---

## De qué trata

En la Práctica 4 de la asignatura se programaron en MATLAB dos compresores JPEG que solo se diferencian en la codificación Huffman:

- **Huffman por defecto:** usa las tablas fijas del estándar ITU T.81.
- **Huffman a medida:** construye unas tablas propias con las frecuencias de cada imagen y las guarda en el fichero comprimido.

Este proyecto los compara experimentalmente: se aplican a **16 imágenes** sin pérdidas con **9 factores de calidad** y se miden el error de la imagen recuperada (**MSE**) y la reducción de tamaño (**RC**), en total 288 compresiones.

![Etapas de los compresores](img/esquema_compresores.png)

*En rojo, la cuantización, única etapa con pérdidas; en azul, la codificación Huffman, la única en la que se diferencian los dos compresores.*

## Resultados principales

1. **Las tablas a medida no cambian la calidad, solo el tamaño.** Los dos compresores dan siempre el mismo MSE (Huffman no pierde información) y el de tablas a medida consigue siempre una RC mayor.
2. **La ventaja de las tablas a medida depende del factor de calidad.** Es máxima con alta calidad en imágenes con mucho detalle (hasta 2 puntos de RC), mínima con factores intermedios y tiende a unos 0,5 puntos con compresión muy fuerte, valor que se explica a partir de la longitud de los códigos de las tablas por defecto.
3. **Lo que decide cuánto se comprime una imagen es su detalle, no su entropía.** La varianza de los coeficientes AC de la DCT (varAC) ordena los resultados mucho mejor que la entropía.
4. **La misma escena con más resolución se comprime mejor** y con menos error (estudio con una sola escena a dos tamaños).
5. **A partir de cierto punto, comprimir más no compensa:** la RC apenas sube mientras el error se dispara.

| Grupo bajo (poco detalle) | Grupo medio | Grupo alto (mucho detalle) |
|---|---|---|
| ![Grupo bajo](BaenaLeon-Arancha/source/resultados/graficas/grupo_1.png) | ![Grupo medio](BaenaLeon-Arancha/source/resultados/graficas/grupo_2.png) | ![Grupo alto](BaenaLeon-Arancha/source/resultados/graficas/grupo_3.png) |

*MSE (escala logarítmica) frente a RC, media de cada grupo de 5 imágenes. Rojo: Huffman por defecto; verde: Huffman a medida.*

La memoria completa, con la metodología y el análisis, está en [`BaenaLeon-Arancha/doc/memoria.pdf`](BaenaLeon-Arancha/doc/memoria.pdf).

## Estructura del repositorio

```
BaenaLeon-Arancha/
├── doc/
│   └── memoria.pdf              Memoria del proyecto
└── source/
    ├── LEEME.txt                Guía detallada de esta carpeta
    ├── jcom_*.m, jdes_*.m       Compresores y descompresores de la Práctica 4
    ├── *.m                      Funciones auxiliares (Práctica 4 y librería de la asignatura)
    ├── bateria.m                Batería de pruebas (16 imágenes × 9 factores × 2 compresores)
    ├── medidas.m                Entropía y varAC de cada imagen
    ├── tablas.m                 Tablas resumen de la memoria
    ├── graficas.m               Gráficas MSE frente a RC
    ├── *.bmp                    Imágenes originales del estudio
    ├── resultados/              CSV, tablas, gráficas y ficheros de los caliQ 50, 100 y 500
    └── seleccion/               Programas en Python usados para seleccionar las imágenes
```

## Cómo reproducir los resultados

En MATLAB, desde la carpeta `BaenaLeon-Arancha/source`:

```matlab
bateria    % comprime y descomprime todo (alrededor de una hora)
medidas    % entropía y varAC de cada imagen
tablas     % tablas resumen
graficas   % gráficas en resultados/graficas
```

Para probar un compresor suelto:

```matlab
RC = jcom_custom('Prop02.bmp', 100);
[MSE, RC] = jdes_custom('Prop02.huc');
```

## Imágenes

- **12 imágenes** de la colección NRC del banco *RGB-BMP Steganalysis Dataset* (Al-Jarrah, 2018), [doi:10.17632/sp4g8h7v8k.1](https://doi.org/10.17632/sp4g8h7v8k.1), licencia CC BY 4.0. Se eligieron con una muestra sistemática y filtros de calidad (sin JPEG previo, sin contorneado ni ampliación).
- **3 fotografías propias** tomadas en formato Apple ProRAW y convertidas a BMP sin pasar por JPEG, más una de ellas a 1024×768 para el estudio del tamaño.
