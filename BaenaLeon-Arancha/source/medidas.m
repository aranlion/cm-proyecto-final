% Caracteristicas de las imagenes 

%  - Calcula para cada imagen, sobre la luminancia Y:
%     - H(Y): entropia del histograma de Y (bits/pixel)
%     - varAC: varianza de los coeficientes AC de la DCT 8x8 de Y
%       (todos los coeficientes salvo el DC de cada bloque)
%  - Usa las mismas funciones de la libreria que los compresores:
%    imlee (lectura y paso a YCbCr) e imdct (DCT 8x8)
%  - Guarda los resultados en 'resultados/medidas.csv'

%% 1. Configuracion

% Todas las imagenes sin extension 
imgs={'NB0121','NB1451','NB0781','NB0101','NB0211','NB0621', ...
      'NB0811','NB1471','NB0591','NB1351','NB0771','NB0821', ...
      'Prop01','Prop02','Prop03','Prop02_1024'};

salida='resultados'; % Carpeta de resultados

if ~exist(salida,'dir')
    mkdir(salida);
end

%% 2. Bucle de imagenes
ancho=zeros(numel(imgs),1);
alto=zeros(numel(imgs),1);
H=zeros(numel(imgs),1);
varAC=zeros(numel(imgs),1);

for i=1:numel(imgs)
    % Lee la imagen y la pasa a YCbCr (dimensiones ampliadas a multiplos de 8)
    %  Xamp: imagen YCbCr ampliada; m, n: alto y ancho originales
    [X, Xamp, tipo, m, n]=imlee(strcat(imgs{i},'.bmp'));
    ancho(i)=n;
    alto(i)=m;

    % 2.1 Entropia de la luminancia, con el tamano original
    %  Y toma valores enteros entre 0 y 255
    Y=Xamp(1:m,1:n,1);
    p=hist(Y(:),0:255)/numel(Y); % Probabilidad de cada nivel
    p=p(p>0);  % Quita los niveles que no aparecen
    H(i)=-sum(p.*log2(p));

    % 2.2 Varianza de los coeficientes AC de la DCT 8x8 de la luminancia
    Xtrans=imdct(Xamp);
    Ytrans=Xtrans(:,:,1);
    % El DC de cada bloque esta en las posiciones (1,1), (1,9), (9,1)...
    esDC=false(size(Ytrans));
    esDC(1:8:end,1:8:end)=true;
    AC=Ytrans(~esDC);
    varAC(i)=var(AC,1); % Varianza poblacional (divide entre N)

    disp(sprintf('%s %s %s %1.3f %s %1.1f', 'Medida', imgs{i}, '- H(Y) =', H(i), '- varAC =', varAC(i)));
end

%% 3. Guarda el CSV
T=table(imgs', ancho, alto, H, varAC, 'VariableNames',{'imagen','ancho','alto','H_Y','varAC'});
writetable(T,fullfile(salida,'medidas.csv'));
disp(T);
disp('Medidas terminadas');