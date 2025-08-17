function [Re, f, hf, pressure_drop] = pipe_friction_calculator(L, D, V, rho, mu, epsilon)
% PIPE_FRICTION_CALCULATOR Calculates frictional head loss in circular pipes
%
% This function calculates the Reynolds number, friction factor, head loss,
% and pressure drop for flow in a straight circular pipe using the 
% Darcy–Weisbach equation.
%
% INPUTS:
%   L       - Pipe length (m)
%   D       - Pipe diameter (m)
%   V       - Average fluid velocity (m/s)
%   rho     - Fluid density (kg/m^3)
%   mu      - Dynamic viscosity (Pa·s or N·s/m^2)
%   epsilon - Pipe roughness (m) [optional, default = 0.0001]
%
% OUTPUTS:
%   Re            - Reynolds number (-)
%   f             - Darcy friction factor (-)
%   hf            - Head loss (m)
%   pressure_drop - Pressure drop (Pa)

% Default roughness if not provided
if nargin < 6
    epsilon = 0.0001; % typical steel pipe roughness (m)
end

% Constants
g = 9.81; % m/s^2

% 1) Reynolds number
Re = (rho * V * D) / mu;

% 2) Friction factor
if Re < 2300
    % Laminar
    f = 64 / Re;
elseif Re > 4000
    % Turbulent — Colebrook–White solved iteratively
    rr = epsilon / D;                 % relative roughness
    f_guess = 0.316 / (Re^0.25);      % Blasius initial guess
    for i = 1:20
        f_new = 1 / ( -2*log10( rr/3.7 + 2.51/(Re*sqrt(f_guess)) ) )^2;
        if abs(f_new - f_guess) < 1e-8
            break;
        end
        f_guess = f_new;
    end
    f = f_new;
else
    % Transition region: interpolate between laminar at Re=2300 and turbulent at Re=4000
    rr = epsilon / D;
    f_lam = 64/2300;
    % Turbulent value at Re=4000 (for interpolation)
    f_guess = 0.316 / (4000^0.25);
    for i = 1:20
        f_turb = 1 / ( -2*log10( rr/3.7 + 2.51/(4000*sqrt(f_guess)) ) )^2;
        if abs(f_turb - f_guess) < 1e-8
            break;
        end
        f_guess = f_turb;
    end
    f = f_lam + (f_turb - f_lam) * (Re - 2300) / (4000 - 2300);
end

% 3) Head loss (Darcy–Weisbach): hf = f * (L/D) * (V^2 / 2g)
hf = f * (L/D) * (V^2/(2*g));

% 4) Pressure drop: ΔP = rho * g * hf
pressure_drop = rho * g * hf;
end
