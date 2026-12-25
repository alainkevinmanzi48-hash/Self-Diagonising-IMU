
%%Author: MANZI Alain Kevin
% Date: 2026-20-12

%% IMU vibration detection and rejection - starter (simulated gyro, one axis)
% Needs MATLAB. Part 4 also needs Simulink. No other toolboxes.
clear; close all; rng(1);

%% 1. Simulate the drone gyro
fs = 1000;  dt = 1/fs;  t = (0:dt:20-dt)';
truth = 0.5*sin(2*pi*0.5*t) + 0.2*sin(2*pi*1.2*t);          % real motion (rad/s)
vib   = 0.30*sin(2*pi*85*t) + 0.12*sin(2*pi*170*t + 0.8);   % motor vibration
meas  = truth + vib + 0.02*randn(size(t));

%% 2. Detect vibration frequencies (FFT of the first 4 s)
%
%%
N = 4*fs;
x = meas(1:N) - mean(meas(1:N));
w = 0.5 - 0.5*cos(2*pi*(0:N-1)'/(N-1));      % Hann window
A = abs(fft(x.*w));  A = A(1:N/2);
f = (0:N/2-1)'*fs/N;
search = A;  search(f < 20) = 0;             % ignore real-motion band
peaks = zeros(1,2);
for k = 1:2
    [~, i] = max(search);
    peaks(k) = f(i);
    search(abs(f - f(i)) < 5) = 0;
end
fprintf('Detected vibration: %.1f Hz and %.1f Hz\n', peaks);

%% 3. Reject: notch filters, compared with a simple low-pass
%
%%
r = 0.97;                                    % notch sharpness (0 to 1)
B = zeros(2,3);  Acoef = zeros(2,3);
notch = meas;
for k = 1:2
    w0 = 2*pi*peaks(k)/fs;
    a = [1, -2*r*cos(w0), r^2];
    b = [1, -2*cos(w0), 1];
    b = b*sum(a)/sum(b);                     % gain of 1 for slow motion
    B(k,:) = b;  Acoef(k,:) = a;
    notch = filter(b, a, notch);
end

w0 = 2*pi*15/fs;  alpha = sin(w0)/sqrt(2);   % 2nd-order low-pass, 15 Hz
bl = [(1-cos(w0))/2, 1-cos(w0), (1-cos(w0))/2];
al = [1+alpha, -2*cos(w0), 1-alpha];
lowpass = filter(bl, al, meas);

keep = t > 1;                                % skip start-up transient
err = @(y) sqrt(mean((y(keep) - truth(keep)).^2));
fprintf('RMS error (rad/s): raw %.4f | low-pass %.4f | notch %.4f\n', ...
    err(meas), err(lowpass), err(notch));

figure;
subplot(2,1,1); plot(f, A); xlim([0 250]); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude'); title('Vibration detection');
subplot(2,1,2); plot(t, meas, t, truth, t, notch); xlim([5 7]); grid on;
legend('Measured','True','Notch filtered'); xlabel('Time (s)'); ylabel('rad/s');

%% 4. Same notch filters in Simulink
%
%%
if exist('new_system') > 0
    mdl = 'imu_vibration_model';
    if bdIsLoaded(mdl), close_system(mdl, 0); end
    new_system(mdl); open_system(mdl);
    simin = [t meas];
    add_block('simulink/Sources/From Workspace', [mdl '/Gyro'], ...
        'VariableName','simin', 'Position',[30 40 100 70]);
    for k = 1:2
        add_block('simulink/Discrete/Discrete Filter', sprintf('%s/Notch%d',mdl,k), ...
            'Numerator', mat2str(B(k,:),17), 'Denominator', mat2str(Acoef(k,:),17), ...
            'SampleTime', num2str(dt), 'Position',[40+110*k 35 110+110*k 75]);
    end
    add_block('simulink/Sinks/To Workspace', [mdl '/Out'], ...
        'VariableName','simout', 'SaveFormat','Array', 'Position',[370 40 440 70]);
    add_line(mdl,'Gyro/1','Notch1/1');
    add_line(mdl,'Notch1/1','Notch2/1');
    add_line(mdl,'Notch2/1','Out/1');
    set_param(mdl,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
        'FixedStep',num2str(dt),'StopTime',num2str(t(end)));
    out = sim(mdl, 'ReturnWorkspaceOutputs','on');
    fprintf('Largest Simulink vs script difference: %.2e\n', ...
        max(abs(out.simout - notch)));
    save_system(mdl);
end