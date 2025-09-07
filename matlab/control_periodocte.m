DAQ_Start(); 
pause(10);

% Lectura inicial de estabilización
try
    [~, ~] = DAQ_Read_1();   
    pause(0.1);   % pequeña pausa para asegurar que la conexión se estabiliza
catch
    warning('Lectura de estabilización fallida, se continua igualmente.');
end

N = 300;              % Numero total de iteraciones
Ts = 0.3;             % Periodo de muestreo en segundos
consigna = 50;        % Valor de referencia para el control

% Inicializacion de vectores para almacenar resultados
tiempos = zeros(1, N);      
tiempo_acum = zeros(1, N);  
nivel = zeros(1, N);        
salida = zeros(1, N);       

t_total = tic;        % Cronometro global
nivel_valido = 0;     % Ultima medida valida almacenada

for i = 1:N
    tStart = tic;     % Cronometro por iteracion

    [Input_0, Input_1] = DAQ_Read_1();  % Lectura de valores desde el sistema

    % Si no llega valor valido, usar la ultima lectura correcta
    if Input_1 == -1
        fprintf("Aviso: No ha llegado el valor a tiempo. Se usa el ultimo valido.\n");
        Input_1 = nivel_valido;
    else
        nivel_valido = Input_1;
    end

    nivel(i) = Input_1;  % Guardar valor de nivel

    % Logica de control tipo rele
    if Input_1 > consigna
        DAQ_Write(0, 0);      % Orden de salida en bajo
        salida(i) = 0;
    else
        DAQ_Write(100, 100);  % Orden de salida en alto
        salida(i) = 100;
    end

    tiempos(i) = toc(tStart);      % Tiempo de ejecucion de la iteracion
    tiempo_acum(i) = toc(t_total); % Tiempo acumulado total

    % Ajuste para asegurar periodo constante Ts
    if tiempos(i) < Ts
        pause(Ts - tiempos(i));    % Esperar hasta completar Ts
        tiempos(i) = Ts;           % Registrar tiempo igual al periodo
    else
        fprintf("Aviso: Iteracion %d excedio Ts\n", i);
    end
end

DAQ_Stop;   % Finaliza la comunicacion

% Guardar resultados para analisis posterior
save('datos_control_nivel_periodo0.3s_3_septiembre_2.mat', 'tiempos', 'tiempo_acum', 'nivel', 'salida');
