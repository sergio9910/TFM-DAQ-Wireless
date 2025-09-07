function [Input_0,Input_1,Input_2,Input_3,Input_4,Input_5,Input_6,Input_7, ...
          Input_8,Input_9,Input_10,Input_11,Input_12,Input_13,Input_14,Input_15] = DAQ_Read()
%% This function reads the value in the inputs of the DAQ (16 channels)

% The Arduino_COM is the global variable that connects the different scripts
global Arduino_COM

Command = uint8(128); % The command to request the values from DAQ

% Send the Command to Arduino
write(Arduino_COM, Command, "uint8");

% Now read 16 values, one per line
Input_0  = str2double(readline(Arduino_COM));  Input_0  = scaleValue(Input_0);
Input_1  = str2double(readline(Arduino_COM));  Input_1  = scaleValue(Input_1);
Input_2  = str2double(readline(Arduino_COM));  Input_2  = scaleValue(Input_2);
Input_3  = str2double(readline(Arduino_COM));  Input_3  = scaleValue(Input_3);
Input_4  = str2double(readline(Arduino_COM));  Input_4  = scaleValue(Input_4);
Input_5  = str2double(readline(Arduino_COM));  Input_5  = scaleValue(Input_5);
Input_6  = str2double(readline(Arduino_COM));  Input_6  = scaleValue(Input_6);
Input_7  = str2double(readline(Arduino_COM));  Input_7  = scaleValue(Input_7);
Input_8  = str2double(readline(Arduino_COM));  Input_8  = scaleValue(Input_8);
Input_9  = str2double(readline(Arduino_COM));  Input_9  = scaleValue(Input_9);
Input_10 = str2double(readline(Arduino_COM));  Input_10 = scaleValue(Input_10);
Input_11 = str2double(readline(Arduino_COM));  Input_11 = scaleValue(Input_11);
Input_12 = str2double(readline(Arduino_COM));  Input_12 = scaleValue(Input_12);
Input_13 = str2double(readline(Arduino_COM));  Input_13 = scaleValue(Input_13);
Input_14 = str2double(readline(Arduino_COM));  Input_14 = scaleValue(Input_14);
Input_15 = str2double(readline(Arduino_COM));  Input_15 = scaleValue(Input_15);

end

% --- Helper function to apply scaling ---
function valOut = scaleValue(valIn)
    if isnan(valIn)
        valOut = -1;     % lectura inválida
    elseif valIn < 0
        valOut = -1;     % ESP32 manda -1 cuando no hay nueva lectura
    else
        valOut = valIn;  % escalar 0–255 a 0–100
    end
end
