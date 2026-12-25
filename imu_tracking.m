%% Step 2: motor speed changes and the notch filters follow it
clear; close all; rng(1);
fs = 1000;  t = (0:1/fs:20-1/fs)';  N = numel(t);
truth = 0.5*sin(2*pi*0.5*t) + 0.2*sin(2*pi*1.2*t);

% Motor frequency: 85 Hz, ramps to 120 Hz between 5 s and 12 s
fm  = interp1([0 5 12 20], [85 85 120 120], t);
ph  = 2*pi*cumsum(fm)/fs;
meas = truth + 0.30*sin(ph) + 0.12*sin(2*ph + 0.8) + 0.02*randn(N,1);

L = 500;  step = 50;  r = 0.95;          % 0.5 s window, update every 0.05 s
w = 0.5 - 0.5*cos(2*pi*(0:L-1)'/(L-1));
nfft = 4096;  f = (0:nfft-1)'*fs/nfft;
band = find(f >= 50 & f <= 150);

fixed = meas;  tracked = meas;  fest = nan(N,1);
f0 = 85;  zF = zeros(2,2);  zT = zeros(2,2);
for n = 1:N
    % Estimate the motor frequency using past samples only
    if n > L && mod(n, step) == 0
        x = meas(n-L:n-1);
        A = abs(fft((x - mean(x)).*w, nfft));
        [~, i] = max(A(band));  i = band(i);
        d = 0.5*(A(i-1)-A(i+1)) / (A(i-1)-2*A(i)+A(i+1));
        f0 = f(i) + d*fs/nfft;
    end
    fest(n) = f0;
    yF = meas(n);  yT = meas(n);
    for k = 1:2                           % fundamental and 2nd harmonic
        [b, a] = notchCoef(k*85, r, fs);
        [yF, zF(:,k)] = filter(b, a, yF, zF(:,k));
        [b, a] = notchCoef(k*f0, r, fs);
        [yT, zT(:,k)] = filter(b, a, yT, zT(:,k));
    end
    fixed(n) = yF;  tracked(n) = yT;
end

keep = t > 1;
err = @(y) sqrt(mean((y(keep) - truth(keep)).^2));
fprintf('RMS error (rad/s): raw %.4f | fixed notch %.4f | tracking notch %.4f\n', ...
    err(meas), err(fixed), err(tracked));

figure;
subplot(2,1,1); plot(t, fm, t, fest, '--'); grid on;
legend('True motor frequency','Estimate','Location','northwest'); ylabel('Hz');
subplot(2,1,2); plot(t, fixed - truth, t, tracked - truth); grid on;
legend('Fixed notch error','Tracking notch error'); xlabel('Time (s)'); ylabel('rad/s');

function [b, a] = notchCoef(f0, r, fs)
c = cos(2*pi*f0/fs);
a = [1, -2*r*c, r^2];
b = [1, -2*c, 1]*sum(a)/(2 - 2*c);
end