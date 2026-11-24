function XScanrec=DecodeScans_custom(CodedY,CodedCb,CodedCr,tam, ...
    BITS_Y_DC,HUFFVAL_Y_DC,BITS_Y_AC,HUFFVAL_Y_AC, ...
    BITS_C_DC,HUFFVAL_C_DC,BITS_C_AC,HUFFVAL_C_AC)

% DecodeScans_custom: Decodifica los tres scans binarios usando Huffman a
% medida

% Entradas:
%   CodedY: String binario con scan Y codificado
%   CodedCb: String binario con scan Cb codificado
%   CodedCr: String binario con scan Cr codificado
%   tam: Tamaño del scan a devolver [mamp namp]
%   BITS_Y_DC, HUFFVAL_Y_DC: Tablas de especificacion Huffman de luminancia DC
%   BITS_Y_AC, HUFFVAL_Y_AC: Tablas de especificacion Huffman de luminancia AC
%   BITS_C_DC, HUFFVAL_C_DC: Tablas de especificacion Huffman de crominancia DC
%   BITS_C_AC, HUFFVAL_C_AC: Tablas de especificacion Huffman de crominancia AC
%       Son las mismas que devolvio EncodeScans_custom
% Salidas:
%  XScanrec: Scans reconstruidos de luminancia Y y crominancia Cb y Cr: Matriz mamp x namp X 3

disptext=1; % Flag de verbosidad
if disptext
    disp('--------------------------------------------------');
    disp('Funcion DecodeScans_custom:');
end

% Instante inicial
tc=cputime;

% Construir tablas Huffman para Luminancia y Crominancia
% Genera Tablas Huffman a medida, a partir de BITS y HUFFVAL recibidos
% Tablas de luminancia
% Tabla Y_DC
[mincode_Y_DC,maxcode_Y_DC,valptr_Y_DC,huffval_Y_DC] = HufDecodTables_custom(BITS_Y_DC,HUFFVAL_Y_DC);
% Tabla Y_AC
[mincode_Y_AC,maxcode_Y_AC,valptr_Y_AC,huffval_Y_AC] = HufDecodTables_custom(BITS_Y_AC,HUFFVAL_Y_AC);
% Tablas de crominancia
% Tabla C_DC
[mincode_C_DC,maxcode_C_DC,valptr_C_DC,huffval_C_DC] = HufDecodTables_custom(BITS_C_DC,HUFFVAL_C_DC);
% Tabla C_AC
[mincode_C_AC,maxcode_C_AC,valptr_C_AC,huffval_C_AC] = HufDecodTables_custom(BITS_C_AC,HUFFVAL_C_AC);

% Decodifica en binario cada Scan
% Las tablas de crominancia se aplican, tanto a Cb, como a Cr
YScanrec=DecodeSingleScan(CodedY,mincode_Y_DC,maxcode_Y_DC,valptr_Y_DC,huffval_Y_DC,mincode_Y_AC,maxcode_Y_AC,valptr_Y_AC,huffval_Y_AC,tam);
CbScanrec=DecodeSingleScan(CodedCb,mincode_C_DC,maxcode_C_DC,valptr_C_DC,huffval_C_DC,mincode_C_AC,maxcode_C_AC,valptr_C_AC,huffval_C_AC,tam);
CrScanrec=DecodeSingleScan(CodedCr,mincode_C_DC,maxcode_C_DC,valptr_C_DC,huffval_C_DC,mincode_C_AC,maxcode_C_AC,valptr_C_AC,huffval_C_AC,tam);
 
% Reconstruye matriz 3-D
XScanrec=cat(3,YScanrec,CbScanrec,CrScanrec);

% Tiempo de ejecucion
e=cputime-tc;

if disptext
    disp('Scans decodificados');
    disp(sprintf('%s %1.6f', 'Tiempo de CPU:', e));
    disp('Terminado DecodeScans_custom');
end