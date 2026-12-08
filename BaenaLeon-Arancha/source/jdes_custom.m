function [MSE,RC]=jdes_custom(fname)

% jdes_custom: Descompresor JPEG con tablas Huffman a medida (leidas del archivo)
%  - Se basa en la segunda mitad de jcomdes (libreria)
%  - Aplica tablas Huffman a medida, almacenadas en el archivo
%  - Lee un archivo comprimido *.huc
%  - Genera y almacena un archivo descomprimido *_des_cus.bmp
%  - Calcula y devuelve:
%     - La relacion de compresion RC
%     - El error cuadratico medio MSE
%  - Visualiza la imagen bitmap original y la descomprimida

% Entradas:
%  fname: Un string con nombre del archivo comprimido *.huc, tal como 'Img08.huc'
%         La imagen original (BMP o JPEG) debe estar en el mismo directorio.
%         Su nombre, con extension, se lee de la cabecera del *.huc
% Salidas:
%  MSE: Error cuadratico medio entre la imagen original y la reconstruida
%  RC: Relacion de compresion (%), respecto al archivo original
%      RC=100*(TO-So)/TO, con TO tamano del archivo original
%      y So tamano del archivo comprimido *.huc


disptext=1; % Flag de verbosidad
if disptext
    disp('--------------------------------------------------');
    disp('Funcion jdes_custom:');
end
 
% Instante inicial
tc=cputime;

% Nombre del archivo sin ruta ni extension
[pathstr,name,ext]=fileparts(fname);

% Lee el archivo comprimido *.huc
% Formato:
%  CABECERA: m (uint16), n (uint16), caliQ (uint16),
%   longitud del nombre del original (uint8),
%   nombre del original con extension (uint8, un byte por caracter)
%  COMPONENTES Y, Cb y Cr:
%   longitud de sbytes (uint32), ultl (uint8), sbytes (uint8)
%  Para cada tabla Y_DC, Y_AC, C_DC y C_AC:
%   longitud de BITS (uint8), BITS (uint8),
%   longitud de HUFFVAL (uint8), HUFFVAL (uint8)

fid=fopen(fname,'r');

% CABECERA
m=double(fread(fid,1,'uint16'));       % Alto de la imagen original (n. de filas)
n=double(fread(fid,1,'uint16'));       % Ancho de la imagen original (n. de columnas)
caliQ=double(fread(fid,1,'uint16'));   % Factor de calidad
lenforig=double(fread(fid,1,'uint8'));       % Longitud del nombre del original
forig=char(fread(fid,lenforig,'uint8'))';    % Nombre del original, con extension

% COMPONENTE Y
lensbytesY=double(fread(fid,1,'uint32'));         % Longitud de sbytes
ultlY=double(fread(fid,1,'uint8'));               % Longitud del ultimo segmento
sbytesY=double(fread(fid,lensbytesY,'uint8'));    % Mensaje comprimido y segmentado

% COMPONENTE Cb
lensbytesCb=double(fread(fid,1,'uint32'));
ultlCb=double(fread(fid,1,'uint8'));
sbytesCb=double(fread(fid,lensbytesCb,'uint8'));

% COMPONENTE Cr
lensbytesCr=double(fread(fid,1,'uint32'));
ultlCr=double(fread(fid,1,'uint8'));
sbytesCr=double(fread(fid,lensbytesCr,'uint8'));

% BITS Y HUFFVAL
% BITS: Numero de palabras codigo de cada longitud (de 1 hasta 16)
% HUFFVAL: Mensajes en orden creciente de longitud de palabra

% Tabla Y_DC
lenBITS_Y_DC=double(fread(fid,1,'uint8'));            % N. de filas de BITS
BITS_Y_DC=double(fread(fid,lenBITS_Y_DC,'uint8'));    % N. de palabras codigo de cada longitud
lenHUFFVAL_Y_DC=double(fread(fid,1,'uint8'));         % N. de filas de HUFFVAL
HUFFVAL_Y_DC=double(fread(fid,lenHUFFVAL_Y_DC,'uint8'));   % Mensajes ordenados por long. de palabra

% Tabla Y_AC
lenBITS_Y_AC=double(fread(fid,1,'uint8'));
BITS_Y_AC=double(fread(fid,lenBITS_Y_AC,'uint8'));
lenHUFFVAL_Y_AC=double(fread(fid,1,'uint8'));
HUFFVAL_Y_AC=double(fread(fid,lenHUFFVAL_Y_AC,'uint8'));

% Tabla C_DC
lenBITS_C_DC=double(fread(fid,1,'uint8'));
BITS_C_DC=double(fread(fid,lenBITS_C_DC,'uint8'));
lenHUFFVAL_C_DC=double(fread(fid,1,'uint8'));
HUFFVAL_C_DC=double(fread(fid,lenHUFFVAL_C_DC,'uint8'));

% Tabla C_AC
lenBITS_C_AC=double(fread(fid,1,'uint8'));
BITS_C_AC=double(fread(fid,lenBITS_C_AC,'uint8'));
lenHUFFVAL_C_AC=double(fread(fid,1,'uint8'));
HUFFVAL_C_AC=double(fread(fid,lenHUFFVAL_C_AC,'uint8'));

fclose(fid);

% Calcula las dimensiones ampliadas a multiplos de 8 (igual que en imlee)
% Las necesita DecodeScans_custom
mpad = rem(m,8); if mpad>0, mpad = 8-mpad; end
npad = rem(n,8); if npad>0, npad = 8-npad; end
mamp=m+mpad; % Alto ampliado de la imagen (n. de filas)
namp=n+npad; % Ancho ampliado de la imagen (n. de columnas)
 
% Convierte cada mensaje de bytes a string binario
CodedY=bytes2bits(sbytesY, ultlY);
CodedCb=bytes2bits(sbytesCb, ultlCb);
CodedCr=bytes2bits(sbytesCr, ultlCr);


% ....................................................................
% Segunda mitad de jcomdes: Descompresion de imagenes basada en transformadas

% Decodifica los tres Scans a partir de strings binarios
XScanrec=DecodeScans_custom(CodedY,CodedCb,CodedCr,[mamp namp], ...
    BITS_Y_DC,HUFFVAL_Y_DC,BITS_Y_AC,HUFFVAL_Y_AC, ...
    BITS_C_DC,HUFFVAL_C_DC,BITS_C_AC,HUFFVAL_C_AC);

% Recupera matrices de etiquetas en orden natural
%  a partir de orden zigzag
Xlabrec=invscan(XScanrec);

% Descuantizacion de etiquetas
Xtransrec=desquantmat(Xlabrec, caliQ);

% Calcula iDCT bidimensional en bloques de 8 x 8 pixeles
% Como resultado, reconstruye una imagen YCbCr con tamaño ampliado
Xamprec = imidct(Xtransrec,m, n);

% Convierte a espacio de color RGB
% Para ycbcr2rgb: % Intervalo [0,255]->[0,1]->[0,255]
Xrecrd=round(ycbcr2rgb(Xamprec/255)*255);
Xrec=uint8(Xrecrd);

% Repone el tamaño original
Xrec=Xrec(1:m,1:n, 1:3);
% ....................................................................

% Guarda la imagen descomprimida en un archivo <nombre>_des_cus.bmp
nombredes=strcat(name,'_des_cus','.bmp');
imwrite(Xrec,nombredes,'bmp');

% Lee la imagen original (nombre leido del *.huc) para compararla con la reconstruida
%  X: Matriz original de la imagen en espacio RGB
%  TO: Tamano del archivo original (en bytes)
[X, ~, ~, ~, ~, ~, ~, TO]=imlee(fullfile(pathstr,forig));

% Calcula el error cuadratico medio MSE entre la imagen original y la reconstruida
MSE=(sum(sum(sum((double(Xrec)-double(X)).^2))))/(m*n*3);
 
% Calcula la relacion de compresion RC (%)
%  So: Tamano del archivo comprimido *.huc
info=dir(fname);
So=info.bytes;
RC=100*(TO-So)/TO;
 
% Tiempo de ejecucion
e=cputime-tc;
 
% Test visual
if disptext
    [m,n,p] = size(X);
    figure('Units','pixels','Position',[100 100 n m]);
    set(gca,'Position',[0 0 1 1]);
    image(X);
    set(gcf,'Name','Imagen original X');
    figure('Units','pixels','Position',[100 100 n m]);
    set(gca,'Position',[0 0 1 1]);
    image(Xrec);
    set(gcf,'Name','Imagen reconstruida Xrec');
end
 
if disptext
    disp(sprintf('%s %2.4f', 'MSE =', MSE));
    disp(sprintf('%s %2.4f', 'RC (%) =', RC));
    disp('Descompresion terminada. Archivo generado:');
    disp(nombredes);
    disp(sprintf('%s %1.6f', 'Tiempo de CPU:', e));
    disp('Terminado jdes_custom');
    disp('--------------------------------------------------');
end


