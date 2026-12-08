%  Tablas resumen para la memoria 

%  - Lee los CSV de bateria.m y medidas.m (carpeta 'resultados')
%  - Genera tres tablas en 'resultados/tablas':
%     1. tabla_imagenes.csv: una fila por imagen con sus medidas (H(Y),
%        varAC) y los resultados para caliQ = 100
%     2. tabla_grupos.csv: media de cada grupo para cada caliQ
%     3. tabla_tamano.csv: Prop02 (640x480) frente a Prop02_1024 (1024x768)
%  - En todas, dRC = RC_custom - RC_dflt (puntos porcentuales)
%    lo que gana el compresor a medida respecto al de por defecto
%  - Solo se guarda un MSE, porque MSE_dflt y MSE_custom son siempre
%    iguales (Huffman no pierde informacion)

%% 1. Configuracion

salida='resultados'; % Carpeta con los CSV
carpetatab=fullfile(salida,'tablas'); % Carpeta de las tablas

% Imagenes por grupo, igual que en graficas.m
bajo ={'Prop03','NB0121','Prop01','NB1451','NB0781'};
medio={'Prop02','NB0101','NB0211','NB0621','NB0811'};
alto ={'NB1471','NB0591','NB1351','NB0771','NB0821'};
grupos={bajo, medio, alto};
nombres={'bajo','medio','alto'};

if ~exist(carpetatab,'dir')
    mkdir(carpetatab);
end

M=readtable(fullfile(salida,'medidas.csv'));  % imagen, ancho, alto, H_Y, varAC

%% 2. Tabla por imagen (caliQ = 100)
imagen={}; grupo={}; H_Y=[]; varAC=[]; MSE=[]; RC_dflt=[]; RC_custom=[]; dRC=[];
for g=1:numel(grupos)
    for i=1:numel(grupos{g})
        name=grupos{g}{i};
        T=readtable(fullfile(salida,strcat(name,'.csv')));
        f=T(T.caliQ==100,:); % Fila de caliQ = 100
        k=find(strcmp(M.imagen,name));  % Fila de la imagen en medidas.csv
        imagen{end+1,1}=name;
        grupo{end+1,1}=nombres{g};
        H_Y(end+1,1)=M.H_Y(k);
        varAC(end+1,1)=M.varAC(k);
        MSE(end+1,1)=f.MSE_dflt; % Igual que MSE_custom
        RC_dflt(end+1,1)=f.RC_dflt;
        RC_custom(end+1,1)=f.RC_custom;
        dRC(end+1,1)=f.RC_custom-f.RC_dflt;
    end
end
T1=table(imagen, grupo, H_Y, varAC, MSE, RC_dflt, RC_custom, dRC);
T1=sortrows(T1,'varAC'); % Ordenada de menor a mayor varAC
writetable(T1,fullfile(carpetatab,'tabla_imagenes.csv'));
disp(T1);

%% 3. Tabla por grupo 
for g=1:numel(grupos)
    % Suma las tablas de las imagenes del grupo y divide entre su numero
    S=readtable(fullfile(salida,strcat(grupos{g}{1},'.csv')));
    for i=2:numel(grupos{g})
        Si=readtable(fullfile(salida,strcat(grupos{g}{i},'.csv')));
        S{:,2:end}=S{:,2:end}+Si{:,2:end};
    end
    S{:,2:end}=S{:,2:end}/numel(grupos{g});
    S.dRC=S.RC_custom-S.RC_dflt;
    S.MSE_custom=[];                         % Igual que MSE_dflt
    S.Properties.VariableNames{'MSE_dflt'}='MSE';
    S.grupo=repmat(nombres(g),height(S),1);
    if g==1
        T2=S;
    else
        T2=[T2; S];
    end
end
T2=T2(:,{'grupo','caliQ','MSE','RC_dflt','RC_custom','dRC'});
writetable(T2,fullfile(carpetatab,'tabla_grupos.csv'));
disp(T2);

%% 4. Tabla del estudio del tamano
A=readtable(fullfile(salida,'Prop02.csv'));
B=readtable(fullfile(salida,'Prop02_1024.csv'));
T3=table(A.caliQ, A.MSE_dflt, B.MSE_dflt, A.RC_dflt, B.RC_dflt, A.RC_custom, B.RC_custom, ...
    'VariableNames',{'caliQ','MSE_640','MSE_1024','RCdflt_640','RCdflt_1024','RCcustom_640','RCcustom_1024'});
writetable(T3,fullfile(carpetatab,'tabla_tamano.csv'));
disp(T3);

disp('Tablas terminadas');