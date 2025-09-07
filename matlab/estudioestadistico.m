TimeVector=tiempos;
mean_time = mean(TimeVector);
median_time = median(TimeVector);
std_time = std(TimeVector);
min_time = min(TimeVector);
max_time = max(TimeVector);

fprintf('Media: %.3f ms\n', mean_time*1000);
fprintf('Mediana: %.3f ms\n', median_time*1000);
fprintf('Desviación estándar: %.3f ms\n', std_time*1000);
fprintf('Mínimo: %.3f ms\n', min_time*1000);
fprintf('Máximo: %.3f ms\n', max_time*1000);

% Visualiza la distribución
histogram(TimeVector*1000);
xlabel('Tiempo de ciclo (ms)');
ylabel('Frecuencia');
title('Distribución de tiempos de respuesta del lazo de control');
