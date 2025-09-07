function [] = DAQ_Stop()
%% This function finalizes the use of the DAQ (close the communication)

    % The Arduino_COM is the global variable that connects the different scripts
    global Arduino_COM

    % Release the COM port (serialport no usa fclose/delete)
    if ~isempty(Arduino_COM) && isa(Arduino_COM,'serialport')
        try, configureCallback(Arduino_COM,"off"); end  % por si hubiera callbacks
        try, flush(Arduino_COM); end                    % limpia buffers
    end

    % El "cierre" real es limpiar la variable
    clear Arduino_COM
    clear global Arduino_COM

end
