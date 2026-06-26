clc;
clear all;


% ================================
% Load stereo audio
% ================================
[left, Fs1] = audioread('L.wav');
[right, Fs2] = audioread('R.wav');

if Fs1 ~= Fs2
    error('Sample rates do not match.');
end
Fs = 200e6;
fprintf('Sampling Frequency: %.0f Hz\n', Fs);
% Truncate to minimum length
N = min(length(left), length(right));
left = left(1:N);
right = right(1:N);
t = (0:N-1)' / Fs;

% ================================
% Frequency axis for fftshift
% ================================
f = (-N/2:N/2-1)*(Fs/N); % Centered frequency axis

% ================================
% Left channel (Figure 1)
% ================================
figure(1);
subplot(2,1,1);
plot(t, left);
title('Left Channel - Time Domain');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

subplot(2,1,2);
spectrum = abs(fftshift(fft(left)))/N;
plot(f, spectrum);
title('Left Channel - Frequency Domain (fftshift)');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([-Fs/2 Fs/2]);

% ================================
% Right channel (Figure 2)
% ================================
figure(2);
subplot(2,1,1);
plot(t, right);
title('Right Channel - Time Domain');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

subplot(2,1,2);
spectrum = abs(fftshift(fft(right)))/N;
plot(f, spectrum);
title('Right Channel - Frequency Domain (fftshift)');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([-Fs/2 Fs/2]);

% ================================
% Sum and difference signals
% ================================
sumSig = left + right;
diffSig = left - right;

% ================================
% Modulate difference signal with 38 kHz subcarrier
% ================================
carrier19 = cos(2*pi*19000*t);
carrier38 = cos(2*pi*38000*t);
modDiff = diffSig .* carrier38;


% ================================
% Pilot tone (Figure 3 - NEW)
% ================================
pilotTone = 0.1 * cos(2*pi*19000*t);

figure(3);
subplot(2,1,1);
plot(t, pilotTone);
title('Pilot Tone (19 kHz) - Time Domain');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

subplot(2,1,2);
spectrum = abs(fftshift(fft(pilotTone)))/N;
plot(f, spectrum);
title('Pilot Tone - Frequency Domain (fftshift)');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([-50e3 50e3]); % Zoom around ±50kHz

% ================================
% Baseband signal (Figure 4)
% ================================
baseband = sumSig + modDiff + pilotTone;

figure(4);
subplot(2,1,1);
plot(t, baseband);
title('Baseband Signal - Time Domain');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

subplot(2,1,2);
spectrum = abs(fftshift(fft(baseband)))/N;
plot(f, spectrum);
title('Baseband Signal - Frequency Domain (fftshift)');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([-100e3 100e3]); % Show ±100kHz range

% ================================
% FM Modulation (Figure 5)
% ================================
kf = 2*pi*7500;  % Frequency deviation constant
phase = 2*pi*93.1e6*t + kf * cumsum(baseband) / Fs;
fmSignal = cos(phase);

figure(5);
subplot(2,1,1);
plot(t(1:1000), fmSignal(1:1000));
title('FM Signal - Time Domain (Zoomed)');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

subplot(2,1,2);
spectrum = abs(fftshift(fft(fmSignal)))/N;
plot(f, spectrum);
title('FM Signal - Frequency Domain (fftshift)');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([93e6 93.2e6]); % Zoom to carrier frequency


% ================================
% Sum and Difference Signals (Unmodulated) - Figure 7
% ================================

% ================================
% Sum and Difference Signals (Unmodulated) - Figure 7
% ================================

figure(7);

% Time-domain: Sum Signal (L + R)
subplot(2,2,1);
plot(t, sumSig);
title('Sum Signal (L + R) - Time Domain');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% Frequency-domain: Sum Signal
sumSpectrum = abs(fftshift(fft(sumSig)))/N;
%sumSpectrum = sumSpectrum / max(abs(sumSpectrum));
subplot(2,2,2);
plot(f, sumSpectrum);
title('Sum Signal (L + R) - Frequency Domain');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([-50e3 50e3]);

% Time-domain: Difference Signal (L - R)
subplot(2,2,3);
plot(t, diffSig .* carrier38);
title('Difference Signal (L - R) - Time Domain');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% Frequency-domain: Difference Signal
diffSpectrum = abs(fftshift(fft(modDiff)))/N;
%diffSpectrum = diffSpectrum/ max(abs(diffSpectrum));
subplot(2,2,4);
plot(f, abs(fftshift(fft(diffSig .* carrier38)))/N);
title('Difference Signal (L - R) - Frequency Domain');
xlabel('Frequency (Hz)'); ylabel('Magnitude'); grid on;
xlim([-50e3 50e3]);
