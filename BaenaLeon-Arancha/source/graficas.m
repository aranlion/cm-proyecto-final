% GRAFICAS MSE vs RC

%  - Lee los CSV que genera bateria.m (carpeta 'resultados')
%  - Dibuja con semilogy (eje Y: MSE en escala logaritmica, eje X: RC (%))
%    la curva de Huffman por defecto y la de Huffman a medida, con el
%    mismo formato que la Figura 1 del guion:
%     1. Una grafica por imagen
%     2. Una grafica por grupo (media de las 5 imagenes del grupo)
%     3. Estudio del tamano: Prop02 (640x480) frente a Prop02_1024 (1024x768)
%  - Guarda cada grafica como PNG en 'resultados/graficas'

% Formato de las lineas (tercer argumento de semilogy):
%  'r+-.' = rojo (r), marcador + y linea de trazo y punto (-.)
%  'g+--' = verde (g), marcador + y linea discontinua (--)
%  'm*-.' y 'b*--' = magenta y azul con marcador *, para la imagen grande
 
%% 1. Configuracion

salida='resultados'; % Carpeta con los CSV
carpetagraf=fullfile(salida,'graficas'); % Carpeta de las graficas

% Imagenes de cada grupo (por varAC)
bajo ={'Prop03','NB0121','Prop01','NB1451','NB0781'};
medio={'Prop02','NB0101','NB0211','NB0621','NB0811'};
alto ={'NB1471','NB0591','NB1351','NB0771','NB0821'};

% Crea la carpeta de las graficas si no existe
if ~exist(carpetagraf,'dir')
    mkdir(carpetagraf);
end

%% 2. Una grafica por imagen
imgs=[bajo medio alto {'Prop02_1024'}];
for i=1:numel(imgs)
    T=readtable(fullfile(salida,strcat(imgs{i},'.csv')));
    dibuja(T, ['MSE vs RC para ' imgs{i} '.bmp'], ...
           fullfile(carpetagraf,strcat(imgs{i},'.png')));
end

%% 3. Una grafica por grupo (media de sus 5 imagenes)
grupos={bajo, medio, alto};
nombres={'actividad baja','actividad media','actividad alta'};
for g=1:numel(grupos)
    % Suma las tablas de las imagenes del grupo y divide entre su numero
    T=readtable(fullfile(salida,strcat(grupos{g}{1},'.csv')));
    for i=2:numel(grupos{g})
        Ti=readtable(fullfile(salida,strcat(grupos{g}{i},'.csv')));
        T{:,2:end}=T{:,2:end}+Ti{:,2:end};
    end
    T{:,2:end}=T{:,2:end}/numel(grupos{g});
    dibuja(T, ['MSE vs RC medio del grupo de ' nombres{g}], ...
           fullfile(carpetagraf,sprintf('grupo_%d.png',g)));
end

%% 4. Estudio del tamano: Prop02 frente a Prop02_1024
T1=readtable(fullfile(salida,'Prop02.csv'));
T2=readtable(fullfile(salida,'Prop02_1024.csv'));
figure;
semilogy(T1.RC_dflt,  T1.MSE_dflt,  'r+-.'); hold on
semilogy(T1.RC_custom,T1.MSE_custom,'g+--');
semilogy(T2.RC_dflt,  T2.MSE_dflt,  'm*-.');
semilogy(T2.RC_custom,T2.MSE_custom,'b*--');
hold off; grid on
xlabel('RC(%)'); ylabel('MSE');
title({'MSE vs RC: influencia del tamano (misma escena)', ...
       ['Factores de Calidad: ' num2str(T1.caliQ')]});
legend('640x480 dflt','640x480 custom','1024x768 dflt','1024x768 custom', ...
       'Location','northwest');
saveas(gcf,fullfile(carpetagraf,'tamano_Prop02.png'));

disp('Graficas terminadas');


%% Funcion auxiliar
function dibuja(T, titulo, fichero)
% Dibuja las curvas dflt (rojo) y custom (verde) de la tabla T
% y guarda la figura en el archivo PNG 'fichero'
% Entradas:
%  T: tabla con columnas caliQ, MSE_dflt, RC_dflt, MSE_custom, RC_custom
%  titulo: primera linea del titulo de la grafica
%  fichero: ruta del PNG donde se guarda
figure;
semilogy(T.RC_dflt,  T.MSE_dflt,  'r+-.'); hold on
semilogy(T.RC_custom,T.MSE_custom,'g+--');
hold off; grid on
xlabel('RC(%)'); ylabel('MSE');
title({titulo, ['Factores de Calidad: ' num2str(T.caliQ')]});
legend('Matlab dflt','Matlab custom','Location','northwest');
saveas(gcf,fichero);
end