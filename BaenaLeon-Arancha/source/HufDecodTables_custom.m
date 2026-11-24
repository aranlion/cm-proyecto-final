function [MINCODE,MAXCODE,VALPTR,HUFFVAL] = HufDecodTables_custom(BITS, HUFFVAL)


% Genera tablas de decodificacion a medida

% Entradas:
%   BITS: Numero de palabras codigo de cada longitud (de 1 hasta 16)
%   HUFFVAL: Mensajes en orden creciente de longitud de palabra
% Salidas:
%   MINCODE: Codigo mas pequeno de cada longitud
%   MAXCODE: Codigo mas grande de cada longitud
%   VALPTR: Indice al primer valor de HUFFVAL que
%       se decodifica con una palabra de long. i
%   HUFFVAL: Es el mismo HUFFVAL de la entrada

% Construye Tablas del Codigo Huffman
[HUFFSIZE, HUFFCODE] = HCodeTables(BITS, HUFFVAL);
% Construye Tablas de Decodificacion Huffman
[MINCODE,MAXCODE,VALPTR]=HDecodingTables(BITS, HUFFCODE);


