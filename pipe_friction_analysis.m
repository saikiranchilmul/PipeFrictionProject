%% PIPE FRICTION HEAD LOSS CALCULATOR
% Uses Darcy–Weisbach equation + Colebrook–White for turbulent flow
% Provides: Re, f, hf (m), ΔP (Pa), and plots vs velocity

clear; clc; close all;

fprintf('==============================================\n');
fprintf('    PIPE FRICTION HEAD LOSS CALCULATOR      \n');
fprintf('==============================================\n');

% Default values (Water at 20°C in steel pipe)
default_L = 50;           % m
default_D = 0.1;          % m (100 mm)
default_V = 2.0;          % m/s
default_rho = 998;        % kg/m^3
default_mu  = 0.001002;   % Pa·s
default_eps = 0.00015;    % m (steel)

fprintf('\nEnter parameters (press Enter for defaults):\n');

% User inputs (with defaults)
s = input(sprintf('Pipe length L [m] [%.0f]: ', default_L), 's'); 
L = default_L; if ~isempty(s), L = str2double(s); end

s = input(sprintf('Pipe diameter D [m] [%.3f]: ', default_D), 's'); 
D = default_D; if ~isempty(s), D = str2double(s); end

s = input(sprintf('Average velocity V [m/s] [%.1f]: ', default_V), 's'); 
V = default_V; if ~isempty(s), V = str2double(s); end

s = input(sprintf('Density rho [kg/m^3] [%.0f]: ', default_rho), 's'); 
rho = default_rho; if ~isempty(s), rho = str2double(s); end

s = input(sprintf('Dynamic viscosity mu [Pa·s] [%.6f]: ', default_mu), 's'); 
mu = default_mu; if ~isempty(s), mu = str2double(s); end

s = input(sprintf('Pipe roughness epsilon [m] [%.5f]: ', default_eps), 's'); 
epsilon = default_eps; if ~isempty(s), epsilon = str2double(s); end

fprintf('\n=== INPUT SUMMARY ===\n');
fprintf('L = %.2f m, D = %.3f m, V = %.2f m/s\n', L, D, V);
fprintf('rho = %.0f kg/m^3, mu = %.6f Pa·s, epsilon = %.5f m\n', rho, mu, epsilon);

[Re, f, hf, dp] = pipe_friction_calculator(L, D, V, rho, mu, epsilon);

g = 9.81;
velocity_head = V^2/(2*g);

fprintf('\n=== RESULTS ===\n');
fprintf('Reynolds number (Re): %.0f\n', Re);
fprintf('Friction factor (f): %.6f\n', f);
fprintf('Head loss (hf): %.3f m\n', hf);
fprintf('Pressure drop (ΔP): %.1f Pa (%.3f kPa)\n', dp, dp/1000);
fprintf('Velocity head (V^2/2g): %.3f m\n', velocity_head);
fprintf('Head loss ratio hf/(V^2/2g): %.2f\n', hf/velocity_head);

% Parametric sweep: Head loss vs Velocity
V_range = linspace(0.5, 5.0, 50);
hf_arr = zeros(size(V_range));
dp_arr = zeros(size(V_range));
Re_arr = zeros(size(V_range));
f_arr = zeros(size(V_range));

for i = 1:numel(V_range)
    [Re_arr(i), f_arr(i), hf_arr(i), dp_arr(i)] = ...
        pipe_friction_calculator(L, D, V_range(i), rho, mu, epsilon);
end

% Plots
figure('Position',[100 100 1200 800]);

subplot(2,3,1);
plot(V_range, hf_arr,'b-','LineWidth',2); grid on;
hold on; plot(V, hf, 'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('Head Loss (m)');
title('Head Loss vs Velocity'); legend('Curve','Input','Location','northwest');

subplot(2,3,2);
plot(V_range, dp_arr/1000,'g-','LineWidth',2); grid on;
hold on; plot(V, dp/1000, 'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('Pressure Drop (kPa)');
title('Pressure Drop vs Velocity'); legend('Curve','Input','Location','northwest');

subplot(2,3,3);
plot(V_range, Re_arr,'m-','LineWidth',2); grid on;
hold on; plot(V, Re,'ro','MarkerFaceColor','r');
yline(2300,'r--','Laminar/Transition'); yline(4000,'r--','Transition/Turbulent');
xlabel('Velocity (m/s)'); ylabel('Reynolds Number');
title('Re vs Velocity'); legend('Curve','Input','Location','northwest');

subplot(2,3,4);
loglog(Re_arr, f_arr,'c-','LineWidth',2); grid on;
hold on; loglog(Re, f, 'ro','MarkerFaceColor','r');
xlabel('Re'); ylabel('f'); title('f vs Re (Moody-style)');
Re_th = logspace(2,6,200);
loglog(Re_th, 64./Re_th, 'k--'); % laminar line
loglog(Re_th, 0.316./(Re_th.^0.25), 'k:'); % Blasius (smooth)
legend('Calculated','Input','Laminar 64/Re','Blasius','Location','southwest');

subplot(2,3,5);
vel_head_curve = V_range.^2/(2*g);
plot(V_range, hf_arr,'b-','LineWidth',2); hold on;
plot(V_range, vel_head_curve,'r--','LineWidth',2); grid on;
xlabel('Velocity (m/s)'); ylabel('Head (m)');
title('Friction Head vs Velocity Head');
legend('hf','V^2/2g','Location','northwest');

subplot(2,3,6);
A = pi*(D/2)^2;
Q_range = A.*V_range;
power_loss = (dp_arr.*Q_range)/1000; % kW
plot(V_range, power_loss,'k-','LineWidth',2); hold on; grid on;
plot(V, (dp*A*V)/1000,'ro','MarkerFaceColor','r');
xlabel('Velocity (m/s)'); ylabel('Power Loss (kW)');
title('Power Loss due to Friction');
legend('Curve','Input','Location','northwest');

sgtitle('Pipe Friction Analysis - Complete Results','FontSize',14,'FontWeight','bold');

fprintf('\n=== NOTES ===\n');
if Re < 2300
    fprintf('Flow regime: Laminar (f = 64/Re)\n');
elseif Re > 4000
    fprintf('Flow regime: Turbulent (Colebrook–White)\n');
else
    fprintf('Flow regime: Transition (interpolated)\n');
end
