function [] = DAQ_Start(Port)
%% This function configures the DAQ communication port

    % The Arduino_COM is the global variable that connects the different scripts
    global Arduino_COM

    % If there is no input argument to select the communication port, 
    % the script uses 'COM3' as standard configuration
    if nargin == 0
        Port = "COM3";
    else
        Port = string(Port);   % aseguramos que es string
    end

    % The COM number depends on each system; it is necessary to confirm 
    % in the "Device Manager"
    BaudRate = 115200;   

    % Create serialport object
    Arduino_COM = serialport(Port, BaudRate);

    % Configure optional parameters
    configureTerminator(Arduino_COM, "CR/LF");   
    flush(Arduino_COM);                       % limpia el buffer de entrada            
end
