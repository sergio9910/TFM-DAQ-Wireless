% Script de caracterizacion del tiempo de respuesta del sistema
% ------------------------------------------------------------
% Este script mide el tiempo de respuesta del sistema completo 
% (lectura de entrada -> procesamiento en MATLAB -> envio de salida), 
% conectando fisicamente la salida del esclavo 1 a la entrada del esclavo 2. 
% De esta manera se puede cerrar un lazo simple tipo rele y medir los 
% tiempos de ejecución con la funcion tic/toc.

DAQ_Start();

% Numero de iteraciones válidas
N = 500;                           
descartar = 10;                    % número de medidas iniciales a descartar
Ntotal = N + descartar;            % total de iteraciones ejecutadas

tiempos_all = zeros(1, Ntotal);            
tiempo_acum_all = zeros(1, Ntotal);        
nivel_all = zeros(1, Ntotal);              
salida_all = zeros(1, Ntotal);             
consigna = 50;                    
nivel_valido = 0;                  

t_total = tic;                    % Cronómetro global

% Bucle principal de medida
for i = 1:Ntotal
    tStart = tic;  % Inicio de cronometro para esta iteración
    
    % Lectura de entradas desde el sistema DAQ
    [Input_0, Input_1] = DAQ_Read_1(); % DAQ_Read_1 es DAQ_Read adaptada a dos esclavos

    % Guarda la lectura de nivel
    nivel_all(i) = Input_1;
    
    % Lógica de control tipo relé
    if Input_1 > consigna
        DAQ_Write(0, 0);
        salida_all(i) = 0;
    else
        DAQ_Write(100);
        salida_all(i) = 100;
    end
    
    % Medición de tiempos
    tiempos_all(i) = toc(tStart);
    tiempo_acum_all(i) = toc(t_total);
end

DAQ_Stop();

% Elimina las 10 primeras medidas
tiempos     = tiempos_all(descartar+1:end);
tiempo_acum = tiempo_acum_all(descartar+1:end);
nivel       = nivel_all(descartar+1:end);
salida      = salida_all(descartar+1:end);

% Mostrar los tiempos medidos por pantalla
disp(tiempos);

% Guardar resultados para análisis / gráficas posteriores
save('datos_respuesta_sistema_brokerinternet.mat', 'tiempos', 'tiempo_acum', 'nivel', 'salida', 'consigna');
