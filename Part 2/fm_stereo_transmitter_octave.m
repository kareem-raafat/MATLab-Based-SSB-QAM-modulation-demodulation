clear ;

% Load stereo audio
[left, Fs1] = audioread('L.wav');
[right, Fs2] = audioread('R.wav');

if Fs1 ~= Fs2
    error('Sample rates do not match.');
end
Fs ~= Fs1;

% Truncate to minimum length
N = min(length(left), length(right));
left = left(1:N);
right = right(1:N);
t = (0:N-1)' / Fs;

% Plot time and frequency domain for left and right channels
plot_signal(left, Fs, 'Left Channel', 1);
plot_signal(right, Fs, 'Right Channel', 2);

% Sum and difference signals
sumSig = left + right;
diffSig = left - right;

% Modulate difference signal with 38 kHz subcarrier
modDiff = modulate_diff(diffSig, Fs);

% Pilot tone (19 kHz)
pilotTone = 0.1 * cos(2*pi*19000*t);

% Baseband signal
baseband = sumSig + modDiff + pilotTone;

% Plot baseband in time domain
figure(3);
plot(t, baseband);
title('Baseband Signal - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

% === Additional Plot 1: Baseband Frequency Domain ===
figure(4);
Nfft = length(baseband);
f = (0:Nfft/2-1)*(Fs/Nfft);
spectrum = abs(fft(baseband));
spectrum = spectrum(1:Nfft/2) / Nfft;
plot(f, spectrum);
title('Baseband Signal - Frequency Domain');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

% === Additional Plot 2: Pilot Tone Time & Frequency ===
figure(5);
subplot(2,1,1);
plot(t, pilotTone);
title('Pilot Tone - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
spectrum = abs(fft(pilotTone));
spectrum = spectrum(1:Nfft/2) / Nfft;
plot(f, spectrum);
title('Pilot Tone - Frequency Domain');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

% FM Modulation
fmSignal = fm_modulate(baseband, Fs, 93.7e6);

% Plot FM signal in time domain (zoomed)
figure(6);
plot(t(1:1000), fmSignal(1:1000));
title('FM Signal (First 1000 Samples) - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;

% === Additional Plot 3: FM Signal Frequency Domain ===
figure(7);
spectrum = abs(fft(fmSignal));
spectrum = spectrum(1:Nfft/2) / Nfft;
plot(f, spectrum);
title('FM Signal - Frequency Domain');
xlabel('Frequency (Hz)');
ylabel('Magnitude');
grid on;

% ----- Functions -----

function plot_signal(sig, Fs, name, figNum)
    N = length(sig);
    t = (0:N-1)/Fs;
    f = (0:N/2-1)*(Fs/N);
    spectrum = abs(fft(sig));
    spectrum = spectrum(1:N/2) / N;

    figure(figNum);
    subplot(2,1,1);
    plot(t, sig);
    title([name ' - Time Domain']);
    xlabel('Time (s)');
    ylabel('Amplitude');
    grid on;

    subplot(2,1,2);
    plot(f, spectrum);
    title([name ' - Frequency Domain']);
    xlabel('Frequency (Hz)');
    ylabel('Magnitude');
    grid on;
end

function modulated = modulate_diff(diffSig, Fs)
    t = (0:length(diffSig)-1)' / Fs;
    carrier19 = cos(2*pi*19000*t);
    carrier38 = 2*(carrier19.^2) - 1;
    modulated = diffSig .* carrier38;
end

function fmSig = fm_modulate(baseband, Fs, fc)
    kf = 2*pi*7500;  % Frequency deviation constant
    t = (0:length(baseband)-1)' / Fs;
    phase = 2*pi*fc*t + kf * cumsum(baseband) / Fs;
    fmSig = cos(phase);
end
    