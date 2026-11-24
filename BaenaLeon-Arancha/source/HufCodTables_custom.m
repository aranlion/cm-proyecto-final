function [ehuf, BITS, HUFFVAL] = HufCodTables_custom(x)

% Genera tablas de codificacion a medida
% Las tablas se construyen con las frecuencias de los valores de x

% Entradas:
%   x: Vector columna con los valores a codificar, enteros en [0, 255]
%       Para una tabla DC: categorias C de las diferencias DC (columna 1 de nn_DC_CP)
%       Para una tabla AC: valores ZCdec (columna 1 de nn_AC_ZCP)
%       En las tablas de crominancia, x contiene los valores de Cb y de Cr juntos
% Salidas
%   ehuf: Es la concatenacion [EHUFCO EHUFSI], donde;
%     EHUFCO: Vector columna con palabras codigo expresadas en decimal
%       Esta indexado por los 256 mensajes de la fuente,
%       en orden creciente de estos (offset 1)
%     EHUFSI: Vector columna con las longitudes de todas las palabras codigo
%       Esta indexado por los 256 mensajes de la fuente,
%       en orden creciente de estos (offset 1)
%   BITS: Numero de palabras codigo de cada longitud (de 1 hasta 16)
%   HUFFVAL: Mensajes en orden creciente de longitud de palabra
%       BITS y HUFFVAL son las tablas de especificacion Huffman
%       Hay que archivarlas, para que el descompresor reconstruya los codigos

% Calcula frecuencias FREQ(i) de enteros i en [0, 255]
FREQ = Freq256(x);

% Carga tablas de especificacion Huffman 
[BITS,HUFFVAL] = HSpecTables(FREQ); % A medida
% Construye Tablas del Codigo Huffman
[HUFFSIZE, HUFFCODE] = HCodeTables(BITS, HUFFVAL);
% Construye Tablas de Codificacion Huffman
[EHUFCO, EHUFSI] = HCodingTables(HUFFSIZE, HUFFCODE, HUFFVAL);
ehuf=[EHUFCO EHUFSI];


