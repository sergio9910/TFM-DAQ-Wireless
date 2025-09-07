% Inicializacion del sistema DAQ
DAQ_Start();  
pause(10);

% Lectura inicial de estabilización
try
    [~, ~] = DAQ_Read_1();   
    pause(0.1);   % pequeña pausa para asegurar que la conexión se estabiliza
catch
    warning('Lectura de estabilización fallida, se continua igualmente.');
end

N = 300;                         % Numero de iteraciones del lazo de control
tiempos = zeros(1, N);           % Vector para almacenar el tiempo de cada iteracion
tiempo_acum = zeros(1, N);       % Vector para almacenar el tiempo acumulado desde el inicio
nivel = zeros(1, N);             % Vector para guardar las lecturas del nivel
salida = zeros(1, N);            % Vector para guardar las salidas aplicadas al sistema
consigna = 50;                   % Valor de referencia (setpoint) para el control tipo rele

t_total = tic;                   % Temporizador global para medir tiempo acumulado
nivel_valido = 0;                % Variable para almacenar la ultima lectura valida

% Bucle principal de control
for i = 1:N
    tStart = tic;                
    
    % Lectura de entradas desde el sistema DAQ
    [Input_0, Input_1] = DAQ_Read_1();

    % Gestion de valores nulos: si no llega la lectura a tiempo, usar la ultima valida
    if Input_1 == -1
        fprintf("No ha llegado el valor a tiempo. Se usa el último válido.\n");
        Input_1 = nivel_valido;  
    else
        nivel_valido = Input_1;  % Actualiza el último valor válido
    end

    % Almacena la lectura actual de nivel
    nivel(i) = Input_1;

    % Logica de control tipo rele:
    % Si el nivel supera la consigna, apaga la salida; si no, la activa
    if Input_1 > consigna
        DAQ_Write(0);          
        salida(i) = 0;           
    else
        DAQ_Write(100);      
        salida(i) = 100;         
    end

    tiempos(i) = toc(tStart);    % Tiempo que tarda en ejecutarse cada iteración
    tiempo_acum(i) = toc(t_total); % Tiempo total acumulado desde el inicio
end

DAQ_Stop();

% Guarda los resultados obtenidos en un archivo .mat para analisis posterior
save('datos_control_nivel_3_septiembre.mat', 'tiempos', 'tiempo_acum', 'nivel', 'salida');
