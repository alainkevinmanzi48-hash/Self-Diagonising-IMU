%%Author: MANZI Alain Kevin
% Date: 2026-20-12


%% Step 3: tracking notch filter inside Simulink
%
%%
clear; close all; rng(1);
fs = 1000;  t = (0:1/fs:20-1/fs)';  N = numel(t);
truth = 0.5*sin(2*pi*0.5*t) + 0.2*sin(2*pi*1.2*t);
fm  = interp1([0 5 12 20], [85 85 120 120], t);
ph  = 2*pi*cumsum(fm)/fs;
meas = truth + 0.30*sin(ph) + 0.12*sin(2*ph + 0.8) + 0.02*randn(N,1);
simin = [t meas];

code = strjoin({
    'function [y, fest] = fcn(u)'
    'persistent buf n f0 z'
    'if isempty(n)'
    '    buf = zeros(500,1); n = 0; f0 = 85; z = zeros(2,2);'
    'end'
    'n = n + 1;'
    'if n > 500 && mod(n,50) == 0      % estimate from past samples only'
    '    w = 0.5 - 0.5*cos(2*pi*(0:499)''/499);'
    '    A = abs(fft((buf - mean(buf)).*w, 4096));'
    '    [~, k] = max(A(206:615));     % 50 to 150 Hz'
    '    i = k + 205;'
    '    d = 0.5*(A(i-1)-A(i+1)) / (A(i-1)-2*A(i)+A(i+1));'
    '    f0 = (i - 1 + d)*1000/4096;'
    'end'
    'y = u;'
    'for h = 1:2                       % fundamental and 2nd harmonic'
    '    r = 0.95;  c = cos(2*pi*h*f0/1000);'
    '    a2 = -2*r*c;  a3 = r^2;'
    '    g = (1 + a2 + a3)/(2 - 2*c);'
    '    x = y;'
    '    y = g*x + z(1,h);'
    '    z(1,h) = -2*c*g*x - a2*y + z(2,h);'
    '    z(2,h) = g*x - a3*y;'
    'end'
    'fest = f0;'
    'buf = [buf(2:end); u];'
    }, newline);

mdl = 'imu_tracking_model';
if bdIsLoaded(mdl), close_system(mdl, 0); end
new_system(mdl); open_system(mdl);
add_block('simulink/Sources/From Workspace', [mdl '/Gyro'], ...
    'VariableName','simin', 'SampleTime','0.001', 'Position',[30 60 100 90]);
add_block('simulink/User-Defined Functions/MATLAB Function', ...
    [mdl '/TrackingNotch'], 'Position',[170 45 310 105]);
chart = find(sfroot, '-isa','Stateflow.EMChart', 'Path',[mdl '/TrackingNotch']);
chart.Script = code;
chart.ChartUpdate = 'DISCRETE';
chart.SampleTime = '0.001';
add_block('simulink/Sinks/To Workspace', [mdl '/Clean'], ...
    'VariableName','clean', 'SaveFormat','Array', 'Position',[380 30 450 60]);
add_block('simulink/Sinks/To Workspace', [mdl '/Freq'], ...
    'VariableName','fest', 'SaveFormat','Array', 'Position',[380 90 450 120]);
add_line(mdl,'Gyro/1','TrackingNotch/1');
add_line(mdl,'TrackingNotch/1','Clean/1');
add_line(mdl,'TrackingNotch/2','Freq/1');
set_param(mdl,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep','0.001','StopTime',num2str(t(end)));
out = sim(mdl, 'ReturnWorkspaceOutputs','on');
save_system(mdl);

keep = t > 1;
fprintf('Simulink tracking RMS error: %.4f rad/s (script got 0.0330)\n', ...
    sqrt(mean((out.clean(keep) - truth(keep)).^2)));
figure;
subplot(2,1,1); plot(t, fm, t, out.fest, '--'); grid on;
legend('True','Estimate','Location','northwest'); ylabel('Hz');
subplot(2,1,2); plot(t, out.clean - truth); grid on;
xlabel('Time (s)'); ylabel('Error (rad/s)');