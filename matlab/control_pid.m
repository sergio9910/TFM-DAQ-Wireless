DAQ_Start();

% Lectura inicial de estabilización
try
    [~, ~] = DAQ_Read_1();   
    pause(0.1);   % pequeña pausa para asegurar que la conexión se estabiliza
catch
    warning('Lectura de estabilización fallida, se continua igualmente.');
end

N = 300;
Ts = 0.5;  % Periodo de muestreo en segundos

% --- Parámetros PID ---
Kp = 2.0;
Ki = 0.5;
Kd = 0.1;

% --- Setpoint ---
setpoint = 50;  % Nivel deseado

% --- Variables para registrar ---
tiempos = zeros(1, N);
tiempo_acum = zeros(1, N);
nivel = zeros(1, N);
salida = zeros(1, N);

% --- Variables internas PID ---
error_prev = 0;
integral = 0;
nivel_valido = 0;

t_total = tic;

for i = 1:N
    tStart = tic;

    % Leer nivel
    [Input_0, Input_1] = DAQ_Read_1();
    if Input_1 == -1
        fprintf("No ha llegado el valor a tiempo. Se usa el último válido.\n");
        Input_1 = nivel_valido;
    else
        nivel_valido = Input_1;
    end
    nivel(i) = Input_1;

    % --- Control PID ---
    error = setpoint - Input_1;
    integral = integral + error * Ts;
    derivative = (error - error_prev) / Ts;

    u = Kp * error + Ki * integral + Kd * derivative;

    % Limitar salida a [0, 100]
    u = max(0, min(100, u));

    % Guardar salida
    salida(i) = u;

    DAQ_Write(u, u);  

    % Actualizar error previo
    error_prev = error;

    % Tiempos
    tiempos(i) = toc(tStart);
    tiempo_acum(i) = toc(t_total);

    % Asegurar periodo fijo
    if tiempos(i) < Ts
        pause(Ts - tiempos(i));
        tiempos(i) = Ts;
    else
        fprintf("Aviso: Iteración %d excedió Ts\n", i);
    end
end

DAQ_Stop();

save('datos_control_nivel_pid.mat', 'tiempos', 'tiempo_acum', 'nivel', 'salida');
