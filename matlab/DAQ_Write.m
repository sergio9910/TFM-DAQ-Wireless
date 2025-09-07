function [] = DAQ_Write(Output_0,Output_1,Output_2,Output_3,Output_4,Output_5,Output_6,Output_7,Output_8,Output_9,Output_10,Output_11)
%% This function writes the desired values in the outputs of the DAQ
% Uses serialport (write with "uint8")

    % The Arduino_COM is the global variable that connects the different scripts
    global Arduino_COM

    % If the user doesn't provide all channels, fill missing with 0
    switch nargin
        case 10, Output_11 = 0;
        case 9,  Output_11 = 0; Output_10 = 0;
        case 8,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0;
        case 7,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0;
        case 6,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0;
        case 5,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0; Output_5 = 0;
        case 4,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0; Output_5 = 0; Output_4 = 0;
        case 3,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0; Output_5 = 0; Output_4 = 0; Output_3 = 0;
        case 2,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0; Output_5 = 0; Output_4 = 0; Output_3 = 0; Output_2 = 0;
        case 1,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0; Output_5 = 0; Output_4 = 0; Output_3 = 0; Output_2 = 0; Output_1 = 0;
        case 0,  Output_11 = 0; Output_10 = 0; Output_9 = 0; Output_8 = 0; Output_7 = 0; Output_6 = 0; Output_5 = 0; Output_4 = 0; Output_3 = 0; Output_2 = 0; Output_1 = 0; Output_0 = 0;
    end

    % Agrupa todas las salidas en un vector
    outputs = [Output_0,Output_1,Output_2,Output_3,Output_4,Output_5, ...
               Output_6,Output_7,Output_8,Output_9,Output_10,Output_11];

    % Ajustar al rango 0–100
    outputs = min(max(outputs,0),100);

    % Escala 0–100 -> 0–255
    outputs = round(255*outputs/100);

    % Command byte
    Command = uint8(64);

    % Envía el comando + todos los valores
    write(Arduino_COM, Command, "uint8");
    write(Arduino_COM, uint8(outputs), "uint8");

end
