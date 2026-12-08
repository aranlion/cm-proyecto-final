function RC=jcom_dflt(fname,caliQ)

% jcom_dflt: Compresor JPEG con tablas Huffman por defecto (ITU T.81)
%  - Se basa en la primera mitad de jcomdes (libreria)
%  - Aplica tablas Huffman por defecto
%  - Genera y almacena un archivo comprimido *.hud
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
%      y So tamano del archivo comprimido *.hud

disptext=1; % Flag de verbosidad
if disptext
    disp('--------------------------------------------------');
    disp('Funcion jcom_dflt:');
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

% Codifica los tres scans, usando Huffman por defecto
[CodedY,CodedCb,CodedCr]=EncodeScans_dflt(XScan); 
% ....................................................................

% Genera el nombre del archivo comprimido <nombre>.hud
% forig=fichero original, se guarda tambien nombre del original con extension porque
% jdes_dflt lo necesita para localizar la imagen y calcular MSE y RC
[pathstr,name,ext]=fileparts(fname);
nombrecomp=strcat(name,'.hud');
forig=strcat(name,ext);

% Convierte cada string binario a bytes
%  sbytes: Mensaje comprimido, segmentado en bytes
%  ultl: Longitud del ultimo segmento sin ceros de relleno
[sbytesY, ultlY]=bits2bytes(CodedY);
[sbytesCb, ultlCb]=bits2bytes(CodedCb);
[sbytesCr, ultlCr]=bits2bytes(CodedCr);

% Escribe el archivo comprimido *.hud
% Formato:
%  CABECERA: m (uint16), n (uint16), caliQ (uint16),
%   longitud del nombre del original (uint8),
%   nombre del original con extension (uint8, un byte por caracter)
%  COMPONENTES: Y, Cb y Cr:
%   longitud de sbytes (uint32), ultl (uint8), sbytes (uint8)
fid=fopen(nombrecomp,'w');

%  CABECERA:
fwrite(fid,m,'uint16');       % Alto de la imagen original (n. de filas)
fwrite(fid,n,'uint16');       % Ancho de la imagen original (n. de columnas)
fwrite(fid,caliQ,'uint16');   % Factor de calidad
fwrite(fid,length(forig),'uint8');   % Longitud del nombre del original
fwrite(fid,forig,'uint8');           % Nombre del original, con extension

%  COMPONENTE Y:
fwrite(fid,length(sbytesY),'uint32');   % Longitud de sbytes. Ocupa 4 bytes
fwrite(fid,ultlY,'uint8');              % Longitud del ultimo segmento
fwrite(fid,sbytesY,'uint8');            % Mensaje comprimido y segmentado

%  COMPONENTE Cb: 
fwrite(fid,length(sbytesCb),'uint32');
fwrite(fid,ultlCb,'uint8');
fwrite(fid,sbytesCb,'uint8');

%  COMPONENTE Cr:
fwrite(fid,length(sbytesCr),'uint32');
fwrite(fid,ultlCr,'uint8');
fwrite(fid,sbytesCr,'uint8');

fclose(fid);

% Calcula la relacion de compresion RC (%)
%  So: Tamano del archivo comprimido *.hud
info=dir(nombrecomp);
So=info.bytes;
RC=100*(TO-So)/TO;
 
% Tiempo de ejecucion
e=cputime-tc;

if disptext
    disp('Compresion terminada. Archivo generado:');
    disp(nombrecomp);
    disp(sprintf('%s %1.6f', 'Tiempo de CPU:', e));
    disp('Terminado jcom_dflt');
    disp('--------------------------------------------------');
end

