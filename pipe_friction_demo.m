%% PIPE FRICTION CALCULATOR - SAMPLE TEST RUN
% Example: Water at 20°C flowing through a 50 m steel pipe (D = 0.1 m)

clear; clc; close all;

fprintf('===============================================\n');
fprintf('  PIPE FRICTION CALCULATOR - SAMPLE TEST RUN  \n');
fprintf('===============================================\n');

% Geometry and roughness
L = 50;          % m
D = 0.1;         % m
epsilon = 0.00015; % m (steel)

% Water at 20°C
rho = 998;           % kg/m^3
mu  = 0.001002;      % Pa·s

% Flow condition
V = 2.0; % m/s

% Area and flow rate
A = pi*(D/2)^2;
Q = A*V;

% Run calculation
[Re, f, hf, dp] = pipe_friction_calculator(L, D, V, rho, mu, epsilon);

% Report
g = 9.81;
vel_head = V^2/(2*g);
power_loss = (dp*Q)/1000; % kW

fprintf('\n=== INPUTS ===\n');
fprintf('L=%.1f m, D=%.3f m, epsilon=%.5f m\n', L, D, epsilon);
fprintf('rho=%.0f kg/m^3, mu=%.6f Pa·s\n', rho, mu);
fprintf('V=%.1f m/s, Q=%.4f m^3/s (%.1f L/min)\n', V, Q, Q*60000);

fprintf('\n=== RESULTS ===\n');
fprintf('Re = %.0f  -> %s\n', Re, ternary(Re<2300,'Laminar', ternary(Re>4000,'Turbulent','Transition')));
fprintf('f  = %.6f\n', f);
fprintf('hf = %.3f m\n', hf);
fprintf('ΔP = %.1f Pa (%.3f kPa)\n', dp, dp/1000);
fprintf('V^2/2g = %.3f m;  hf/(V^2/2g) = %.2f\n', vel_head, hf/vel_head);
fprintf('Power loss = %.3f kW\n', power_loss);

% Quick plots for comparison vs velocity
V_test = linspace(0.5, 4.0, 30);
hf_test = zeros(size(V_test));
dp_test = zeros(size(V_test));
Re_test = zeros(size(V_test));
f_test  = zeros(size(V_test));
power_test = zeros(size(V_test));

for i=1:numel(V_test)
    [Re_test(i), f_test(i), hf_test(i), dp_test(i)] = ...
        pipe_friction_calculator(L, D, V_test(i), rho, mu, epsilon);
    Q_i = A*V_test(i);
    power_test(i) = (dp_test(i)*Q_i)/1000;
end

figure('Position',[80 80 1200 700]);

subplot(2,3,1);
plot(V_test, hf_test,'b-','LineWidth',2); grid on; hold on;
plot(V, hf,'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('Head Loss (m)'); title('hf vs V');

subplot(2,3,2);
plot(V_test, dp_test/1000,'g-','LineWidth',2); grid on; hold on;
plot(V, dp/1000,'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('ΔP (kPa)'); title('ΔP vs V');

subplot(2,3,3);
plot(V_test, Re_test,'m-','LineWidth',2); grid on; hold on;
plot(V, Re,'ro','MarkerFaceColor','r');
yline(2300,'k--'); yline(4000,'k--');
xlabel('Velocity (m/s)'); ylabel('Re'); title('Re vs V');

subplot(2,3,4);
plot(V_test, f_test,'c-','LineWidth',2); grid on; hold on;
plot(V, f,'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('f'); title('f vs V');

subplot(2,3,5);
plot(V_test, power_test,'k-','LineWidth',2); grid on; hold on;
plot(V, power_loss,'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('Power (kW)'); title('Power vs V');

subplot(2,3,6);
loglog(Re_test, f_test,'r-','LineWidth',2); grid on; hold on;
loglog(Re, f,'ro','MarkerFaceColor','r');
Re_th = logspace(2,6,200);
loglog(Re_th, 64./Re_th,'b--');     % laminar
loglog(Re_th, 0.316./(Re_th.^0.25),'g--'); % Blasius
xlabel('Re'); ylabel('f'); title('Moody-style'); 
legend('Calc','Point','Laminar','Blasius','Location','southwest');

% Helper local function for inline conditionals
function out = ternary(cond, a, b)
if cond, out = a; else, out = b; end
end
