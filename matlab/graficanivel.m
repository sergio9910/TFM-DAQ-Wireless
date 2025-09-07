figure;
yyaxis left
plot(tiempo_acum, nivel, '-b', 'LineWidth', 1.5);
ylabel('Nivel medido (%)');
ylim([-10 110]);

yyaxis right
stairs(tiempo_acum, salida, '-r', 'LineWidth', 1.5);
ylabel('Señal de salida (%)');
ylim([-10 110]);

xlabel('Tiempo acumulado (s)');
title('Respuesta del lazo de control');
legend('Nivel', 'Salida (actuador)');
grid on;
