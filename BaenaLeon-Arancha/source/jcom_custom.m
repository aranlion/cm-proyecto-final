function RC=jcom_custom(fname, caliQ)

% jcom_custom: Compresor JPEG con tablas Huffman a medida para cada imagen
%  - Se basa en la primera mitad de jcomdes (libreria)
%  - Aplica tablas Huffman a medida, calculadas con las frecuencias de la imagen
%  - Genera y almacena un archivo comprimido *.huc
%  - Calcula y devuelve la relacion de compresion RC

% Entradas:
%  fname: Un string con nombre de archivo, incluido sufijo
%         Admite BMP y JPEG, indexado y truecolor
%  caliQ: Factor de calidad (entero positivo >= 1)
%         100: calidad estandar
%         >100: menor calidad
%         <100: mayor calidad
% Salidas:
%  RC: Relacion de compresion (%), respecto al archivo original
%      RC=100*(TO-So)/TO, con TO tamano del archivo original
%      y So tamano del archivo comprimido *.huc

disptext=1; % Flag de verbosidad
if disptext
    disp('--------------------------------------------------');
    disp('Funcion jcom_custom:');
end
 
% Instante inicial
tc=cputime;


% ....................................................................
% Primera mitad de jcomdes: Compresion de imagenes basada en transformadas

% Lee archivo de imagen
% Convierte a espacio de color YCbCr
% Amplia dimensiones a multiplos de 8
%  X: Matriz original de la imagen en espacio RGB
%  Xamp: Matriz ampliada de la imagen en espacio YCbCr
[X, Xamp, tipo, m, n, mamp, namp, TO]=imlee(fname);

% Calcula DCT bidimensional en bloques de 8 x 8 pixeles
Xtrans = imdct(Xamp);

% Cuantizacion de coeficientes
Xlab=quantmat(Xtrans, caliQ);

% Genera un scan por cada componente de color
%  Cada scan es una matriz mamp x namp
%  Cada bloque se reordena en zigzag
XScan=scan(Xlab);

% Codifica los tres scans, usando Huffman a medida
% Ademas de los strings binarios, devuelve las tablas de especificacion
%  BITS y HUFFVAL de las 4 tablas, que hay que archivar

[CodedY,CodedCb,CodedCr, ...
    BITS_Y_DC,HUFFVAL_Y_DC,BITS_Y_AC,HUFFVAL_Y_AC, ...
    BITS_C_DC,HUFFVAL_C_DC,BITS_C_AC,HUFFVAL_C_AC]=EncodeScans_custom(XScan);
% ....................................................................

% Genera el nombre del archivo comprimido <nombre>.huc
% forig=fichero original, se guarda tambien nombre del original con extension
% porque jdes_custom lo necesita para localizar la imagen y calcular MSE y RC
[pathstr,name,ext]=fileparts(fname);
nombrecomp=strcat(name,'.huc');
forig=strcat(name,ext);

% Convierte cada string binario a bytes
%  sbytes: Mensaje comprimido, segmentado en bytes
%  ultl: Longitud del ultimo segmento sin ceros de relleno
[sbytesY, ultlY] = bits2bytes(CodedY);
[sbytesCb, ultlCb] = bits2bytes(CodedCb);
[sbytesCr, ultlCr] = bits2bytes(CodedCr);

% Escribe el archivo comprimido *.huc
% Formato:
%  CABECERA: m (uint16), n (uint16), caliQ (uint16),
%   longitud del nombre del original (uint8),
%   nombre del original con extension (uint8, un byte por caracter)
%  COMPONENTES Y, Cb y Cr:
%   longitud de sbytes (uint32), ultl (uint8), sbytes (uint8)
%  Para cada tabla Y_DC, Y_AC, C_DC y C_AC:
%   longitud de BITS (uint8), BITS (uint8),
%   longitud de HUFFVAL (uint8), HUFFVAL (uint8)
fid=fopen(nombrecomp,'w');

% CABECERA
fwrite(fid,m,'uint16');       % Alto de la imagen original (n. de filas)
fwrite(fid,n,'uint16');       % Ancho de la imagen original (n. de columnas)
fwrite(fid,caliQ,'uint16');   % Factor de calidad
fwrite(fid,length(forig),'uint8');   % Longitud del nombre del original
fwrite(fid,forig,'uint8');           % Nombre del original, con extension

% COMPONENTE Y
fwrite(fid,length(sbytesY),'uint32');   % Longitud de sbytes. Ocupa 4 bytes
fwrite(fid,ultlY,'uint8');              % Longitud del ultimo segmento
fwrite(fid,sbytesY,'uint8');            % Mensaje comprimido y segmentado

% COMPONENTE Cb
fwrite(fid,length(sbytesCb),'uint32');
fwrite(fid,ultlCb,'uint8');
fwrite(fid,sbytesCb,'uint8');

% COMPONENTE Cr
fwrite(fid,length(sbytesCr),'uint32');
fwrite(fid,ultlCr,'uint8');
fwrite(fid,sbytesCr,'uint8');

% BITS Y HUFFVAL
% BITS: Numero de palabras codigo de cada longitud (de 1 hasta 16)
% HUFFVAL: Mensajes en orden creciente de longitud de palabra

% Tabla Y_DC
fwrite(fid,length(BITS_Y_DC),'uint8');      % N. de filas de BITS
fwrite(fid,BITS_Y_DC,'uint8');              % N. de palabras codigo de cada longitud
fwrite(fid,length(HUFFVAL_Y_DC),'uint8');   % N. de filas de HUFFVAL
fwrite(fid,HUFFVAL_Y_DC,'uint8');           % Mensajes ordenados por long. de palabra

% Tabla Y_AC
fwrite(fid,length(BITS_Y_AC),'uint8');
fwrite(fid,BITS_Y_AC,'uint8');
fwrite(fid,length(HUFFVAL_Y_AC),'uint8');
fwrite(fid,HUFFVAL_Y_AC,'uint8');

% Tabla C_DC
fwrite(fid,length(BITS_C_DC),'uint8');
fwrite(fid,BITS_C_DC,'uint8');
fwrite(fid,length(HUFFVAL_C_DC),'uint8');
fwrite(fid,HUFFVAL_C_DC,'uint8');

% Tabla C_AC
fwrite(fid,length(BITS_C_AC),'uint8');
fwrite(fid,BITS_C_AC,'uint8');
fwrite(fid,length(HUFFVAL_C_AC),'uint8');
fwrite(fid,HUFFVAL_C_AC,'uint8');

fclose(fid);

% Calcula la relacion de compresion RC (%)
%  So: Tamano del archivo comprimido *.huc
info=dir(nombrecomp);
So=info.bytes;
RC=100*(TO-So)/TO;

% Tiempo de ejecucion
e=cputime-tc;

if disptext
    disp('Compresion terminada. Archivo generado:');
    disp(nombrecomp);
    disp(sprintf('%s %1.6f', 'Tiempo de CPU:', e));
    disp('Terminado jcom_custom');
    disp('--------------------------------------------------');
end

