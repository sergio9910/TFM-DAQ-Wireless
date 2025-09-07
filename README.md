# TFM - Sistema DAQ inalámbrico con ESP32 y MQTT

Este repositorio contiene el código desarrollado para el Trabajo Fin de Máster 
"Desarrollo de una tarjeta de adquisición de datos inalámbrica e implementación de un lazo de control".

## Contenido
- **maestro/**: Firmware del nodo maestro (ESP32).
- **esclavos/**: Firmware de los nodos esclavos (ESP32).
- **matlab/**: Scripts de MATLAB para interacción con el sistema (DAQ_Start, DAQ_Read, DAQ_Write, etc.).
- **raspberry/**: Configuración del broker MQTT (Mosquitto).

## Requisitos
- Arduino IDE con soporte para ESP32.
- MATLAB con acceso a puertos serie.
- Raspberry Pi con Mosquitto configurado como broker.
