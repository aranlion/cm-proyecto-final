% BATERIA  de pruebas del proyecto final.
%
%  - Comprime y descomprime cada imagen con:
%     - Huffman por defecto: jcom_dflt / jdes_dflt
%     - Huffman a medida:    jcom_custom / jdes_custom
%  - Repite el proceso para cada factor de calidad de Q
%  - Guarda MSE y RC de cada imagen en un archivo <imagen>.csv
%  - Para los factores de calidad de Qfijos, conserva una copia de los
%    comprimidos (*.hud, *.huc) y de los descomprimidos (*_des_def.bmp,
%    *_des_cus.bmp), con el factor de calidad en el nombre
%  - Si el CSV de una imagen ya existe, la salta (permite reanudar
%    la bateria si se corta la sesion)

% Salida:
%  Carpeta 'resultados' con un CSV por imagen y los archivos copiados
%  Columnas del CSV: caliQ, MSE_dflt, RC_dflt, MSE_custom, RC_custom
 
%% 1. Configuracion
 
% Imagenes del estudio, sin extension
imgs={'NB0121','NB1451','NB0781','NB0101','NB0211','NB0621', ...
      'NB0811','NB1471','NB0591','NB1351','NB0771','NB0821', ...
      'Prop01','Prop02','Prop03','Prop02_1024'};
 
Q=[10 25 50 75 100 150 200 500 1000]; % Factores de calidad
Qfijos=[50 100 500]; % Factores cuyos archivos se conservan
salida='resultados'; % Carpeta de resultados
 
% Crea la carpeta de resultados si no existe
if ~exist(salida,'dir')
    mkdir(salida);
end
 
% Instante inicial (tiempo real, no de CPU)
tini=tic;
 
%% 2. Bucle de imagenes
for i=1:numel(imgs)
    name=imgs{i};
    nombrecsv=fullfile(salida,strcat(name,'.csv'));
 
    % 2.1 Salta la imagen si su CSV ya existe
    if exist(nombrecsv,'file')
        disp(sprintf('%s %s', 'Ya procesada, se salta:', name));
        continue
    end
 
    % Una fila por factor de calidad
    %  5: caliQ, MSE_dflt, RC_dflt, MSE_custom, RC_custom
    R=zeros(numel(Q),5);
 
    % 2.2 Bucle de factores de calidad
    for k=1:numel(Q)
        % Huffman por defecto
        jcom_dflt(strcat(name,'.bmp'),Q(k));
        [MSEd,RCd]=jdes_dflt(strcat(name,'.hud'));
        close all  % jdes abre 2 figuras en cada llamada
 
        % Huffman a medida: comprime <imagen>.bmp -> <imagen>.huc
        % y descomprime <imagen>.huc -> <imagen>_des_cus.bmp
        jcom_custom(strcat(name,'.bmp'),Q(k));
        [MSEc,RCc]=jdes_custom(strcat(name,'.huc'));
        close all

        % Guarda los cuatro resultados en la fila k
        R(k,:)=[Q(k) MSEd RCd MSEc RCc];
 
        % 2.3 Copia los archivos de los factores fijos
        %  Cada llamada sobrescribe los archivos anteriores, por eso se
        %  copian a una subcarpeta por factor de calidad
        %  (p.ej. resultados/caliQ_50)
        if ismember(Q(k),Qfijos)
            carpetaQ=fullfile(salida,sprintf('caliQ_%d',Q(k)));
            if ~exist(carpetaQ,'dir')
                mkdir(carpetaQ);
            end
            copyfile(strcat(name,'.hud'),         carpetaQ);
            copyfile(strcat(name,'.huc'),         carpetaQ);
            copyfile(strcat(name,'_des_def.bmp'), carpetaQ);
            copyfile(strcat(name,'_des_cus.bmp'), carpetaQ);
        end
    end
 
    % 2.4 Guarda el CSV de la imagen
    T=array2table(R,'VariableNames',{'caliQ','MSE_dflt','RC_dflt','MSE_custom','RC_custom'});
    writetable(T,nombrecsv);
    disp(sprintf('%s %s %s %1.1f %s', 'Terminada', name, '- tiempo acumulado:', toc(tini)/60, 'min'));
end
 
disp('Bateria terminada');
 