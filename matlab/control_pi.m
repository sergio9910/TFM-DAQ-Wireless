%% Control PI básico para planta de nivel (ESP32 + MQTT + MATLAB)

DAQ_Start();
pause(2);  % pequeña espera inicial

% Lectura de estabilización (opcional)
try
    [~, ~] = DAQ_Read_1();
    pause(0.1);
catch
    warning('Lectura de estabilización fallida, se continúa igualmente.');
end

% Parámetros de prueba
N        = 300;    % nº de iteraciones
Ts       = 0.5;    % periodo de muestreo [s]
setpoint = 50;     % referencia [0..100]

% PI (ajustar en pruebas)
Kp = 1.0;
Ki = 0.08;

% Límites salida
u_min = 0; 
u_max = 100;

% Registro
tiempos     = zeros(1, N);
tiempo_acum = zeros(1, N);
nivel       = zeros(1, N);
salida      = zeros(1, N);

% Estado interno
integral      = 0;
nivel_valido  = 0;
t_total       = tic;

for i = 1:N
    tStart = tic;

    % Lectura
    [~, m] = DAQ_Read_1();
    if m == -1
        % si no llega a tiempo, usa la última válida
        m = nivel_valido;
    else
        nivel_valido = m;
    end
    nivel(i) = m;

    % Control PI
    e = setpoint - m;

    % integra
    integral = integral + e*Ts;

    % salida antes de saturar
    u_unsat = Kp*e + Ki*integral;

    % saturación
    u = min(max(u_unsat, u_min), u_max);

    % anti-windup sencillo: si saturó, deshaz la integración de este ciclo
    if u ~= u_unsat
        integral = integral - e*Ts;
    end

    % aplicar salida 
    salida(i) = u;
    DAQ_Write(u, u);

    % tiempos
    tiempos(i)     = toc(tStart);
    tiempo_acum(i) = toc(t_total);

    % asegurar periodo fijo
    if tiempos(i) < Ts
        pause(Ts - tiempos(i));
        tiempos(i) = Ts;
    else
        % si se excede Ts, se registra tal cual
    end
end

DAQ_Stop();

% Guardar resultados
save('datos_PI_basico.mat', 'tiempos', 'tiempo_acum', 'nivel', 'salida', ...
     'Kp','Ki','Ts','setpoint');
