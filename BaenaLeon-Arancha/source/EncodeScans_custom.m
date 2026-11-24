function [CodedY,CodedCb,CodedCr, ...
    BITS_Y_DC,HUFFVAL_Y_DC,BITS_Y_AC,HUFFVAL_Y_AC, ...
    BITS_C_DC,HUFFVAL_C_DC,BITS_C_AC,HUFFVAL_C_AC]=EncodeScans_custom(XScan)

% EncodeScans_custom: Codifica en binario los tres scan usando Huffman a
% medida

% Entradas:
%  XScan: Scans de luminancia Y y crominancia Cb y Cr: Matriz mamp x namp X 3
%  compuesta de:
%   YScan: Scan de luminancia Y: Matriz mamp x namp
%   CbScan: Scan de crominancia Cb: Matriz mamp x namp
%   CrScan: Scan de crominancia Cr: Matriz mamp x namp
% Salidas:
%   CodedY: String binario con scan Y codificado
%   CodedCb: String binario con scan Cb codificado
%   CodedCr: String binario con scan Cr codificado

%   BITS_Y_DC, HUFFVAL_Y_DC: Tablas de especificacion Huffman de luminancia DC
%   BITS_Y_AC, HUFFVAL_Y_AC: Tablas de especificacion Huffman de luminancia AC
%   BITS_C_DC, HUFFVAL_C_DC: Tablas de especificacion Huffman de crominancia DC
%   BITS_C_AC, HUFFVAL_C_AC: Tablas de especificacion Huffman de crominancia AC
%       Las tablas de crominancia se aplican, tanto a Cb, como a Cr

disptext=1; % Flag de verbosidad
if disptext
    disp('--------------------------------------------------');
    disp('Funcion EncodeScans_custom:');
end

% Instante inicial
tc=cputime;

% Separa las matrices bidimensionales 
%  para procesar separadamente
YScan=XScan(:,:,1);
CbScan=XScan(:,:,2);
CrScan=XScan(:,:,3);

% Recolectar valores a codificar
[Y_DC_CP, Y_AC_ZCP]=CollectScan(YScan);
[Cb_DC_CP, Cb_AC_ZCP]=CollectScan(CbScan);
[Cr_DC_CP, Cr_AC_ZCP]=CollectScan(CrScan);

% Construir tablas Huffman para Luminancia y Crominancia
% Genera Tablas Huffman a medida, con las frecuencias de los valores de la imagen
% La variable ehuf_X_X es la concatenacion [EHUFCO EHUFSI]
% Se devuelven tambien BITS y HUFFVAL, que se archivaran
% Tablas de luminancia
% Tabla Y_DC: Categorias C de las diferencias DC de Y
[ehuf_Y_DC, BITS_Y_DC, HUFFVAL_Y_DC] = HufCodTables_custom(Y_DC_CP(:,1));
% Tabla Y_AC: Valores ZCdec de los coeficientes AC de Y
[ehuf_Y_AC, BITS_Y_AC, HUFFVAL_Y_AC] = HufCodTables_custom(Y_AC_ZCP(:,1));
% Tablas de crominancia
% Tabla C_DC: Categorias C de las diferencias DC de Cb y de Cr
[ehuf_C_DC, BITS_C_DC, HUFFVAL_C_DC] = HufCodTables_custom([Cb_DC_CP(:,1); Cr_DC_CP(:,1)]);
% Tabla C_AC: Valores ZCdec de los coeficientes AC de Cb y de Cr
[ehuf_C_AC, BITS_C_AC, HUFFVAL_C_AC] = HufCodTables_custom([Cb_AC_ZCP(:,1); Cr_AC_ZCP(:,1)]);

% Codifica en binario cada Scan
% Las tablas de crominancia, ehuf_C_DC y ehuf_C_AC, se aplican, tanto a Cb, como a Cr
CodedY=EncodeSingleScan(YScan, Y_DC_CP, Y_AC_ZCP, ehuf_Y_DC, ehuf_Y_AC);
CodedCb=EncodeSingleScan(CbScan, Cb_DC_CP, Cb_AC_ZCP, ehuf_C_DC, ehuf_C_AC);
CodedCr=EncodeSingleScan(CrScan, Cr_DC_CP, Cr_AC_ZCP, ehuf_C_DC, ehuf_C_AC);

% Tiempo de ejecucion
e=cputime-tc;

if disptext
    disp('Componentes codificadas en binario');
    disp(sprintf('%s %1.6f', 'Tiempo de CPU:', e));
    disp('Terminado EncodeScans_custom');
end