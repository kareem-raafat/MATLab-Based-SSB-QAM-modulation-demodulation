close all;
clear;

%% ========================
 % Function: Hilbert Transform
function x_hilbert = hilbert_transform(x)
    N = length(x);
    X = fft(x);

    H = zeros(size(X));
    H(1) = 1;
    if mod(N,2) == 0
        H(2:N/2) = 2;
        H(N/2+1) = 1;
    else
        H(2:(N+1)/2) = 2;

    end
    H = reshape(H, size(X));  % Ensure shape compatibility

    x_hilbert = ifft(X .* H);  % Must return complex output
end

%% ========================
function y = ssbmod_custom(x, fc, fs, sideband)
  t = (0:length(x)-1)'/fs;  % Use column vector (') to match x

    
    % Generate analytic signal
    x_analytic = hilbert_transform(x); % Produces a complex signal with suppressed negative frequencies
    
    if strcmpi(sideband, 'upper')
        y = real(x_analytic .* exp(1j*2*pi*fc*t));
    elseif strcmpi(sideband, 'lower')
        y = real(x_analytic .* exp(-1j*2*pi*fc*t));
    else
        error('sideband must be ''upper'' or ''lower''');
    end
end

%% ========================
 % Function: SSB Demodulation
function x_rec = ssb_demodulate(ssb_sig, fc, fs, side, phi, delta_f)
    t = (0:length(ssb_sig)-1)' / fs;

    if strcmpi(side, 'usb')
        lo = cos(2*pi*(fc + delta_f)*t + phi);
    elseif strcmpi(side, 'lsb')
        lo = cos(2*pi*(fc - delta_f)*t + phi);
    else
        error('Side must be ''usb'' or ''lsb''');
    end

    demod = 2 * ssb_sig(:) .* lo;
    [b, a] = butter(8, 15000/(fs/2));  % LPF for voice %% 7000 for voice - 15000 for test 
    x_rec = filter(b, a, demod);
end

%% ========================
% Parameters
fs = 500000;                 % Modulation sampling rate
fc = 100000;                 % Carrier frequency
Fs_audio = 44100;            % Audio sampling rate
duration = 4;                % Duration of each recording (seconds)

%% test parameter for test signal 
%{
t = -0.01:1/fs:0.01 ;         %% for test signal sinc(5000t)
%}
%% ========================
    % Phase and frequency error setup
phi = deg2rad(30);           % Phase error in radians
delta_f = 200;                % Frequency offset in Hz

%% audio recording and resampling
% Audio Recorder Setup
recObj = audiorecorder(Fs_audio, 16, 1);

% Record Audio 1
disp('Recording Signal 1...');
recordblocking(recObj, duration);
signal_1 = getaudiodata(recObj);

% Playback Original Signals
disp('Playing Original Signal 1');
sound(signal_1, Fs_audio);
pause(duration + 0.5);

% Resample to match modulation rate
signal_1 = resample(signal_1, fs, Fs_audio);
t = (0:length(signal_1)-1)/fs;
%
%% test signals 
%{
signal_1 = sinc(7000 * t);
%}

%% Mod / De-mod 
    % Modulate using custom SSB functions
usb = ssbmod_custom(signal_1, fc, fs, 'upper');
lsb = ssbmod_custom(signal_1, fc, fs, 'lower');

    % Composite modulated signal
u_t = usb + lsb;  

    % Demodulate using custom function (with freq/phase error)
recovered1 = ssb_demodulate(usb, fc, fs, 'usb', phi, delta_f);
recovered2 = ssb_demodulate(lsb, fc, fs, 'lsb', phi, delta_f);

%% resample and playback 

% Resample to audio rate
recovered1_audio = resample(recovered1, Fs_audio, fs);
recovered2_audio = resample(recovered2, Fs_audio, fs);

% Normalize recovered audio
recovered1_audio = recovered1_audio / max(abs(recovered1_audio));
recovered2_audio = recovered2_audio / max(abs(recovered2_audio));

% Playback Recovered Signals
disp('Playing Recovered USB');
sound(recovered1_audio, Fs_audio);
pause(length(recovered1_audio)/Fs_audio + 0.5);

disp('Playing Recovered LSB');
sound(recovered2_audio, Fs_audio);
pause(duration + 0.5);


%% ========================
    % Compute FFTs
N = length(signal_1);
f = (-N/2:N/2-1)*(fs/N);  % Frequency axis

    % USB & LSB of both signals
usb = ssbmod_custom(signal_1, fc, fs, 'upper');
lsb = ssbmod_custom(signal_1, fc, fs, 'lower');

    % Compute FFTs
S1 = fftshift(abs(fft(signal_1, N)));
USB1 = fftshift(abs(fft(usb, N)));
LSB1 = fftshift(abs(fft(lsb, N)));
UT = fftshift(abs(fft(u_t, N)));
R1 = fftshift(abs(fft(recovered1, N)));
R2 = fftshift(abs(fft(recovered2, N)));

%% Plotting 
figure;

% === Signal 1 ===
subplot(3,2,1);
plot((0:N-1)/fs, signal_1);
title('Signal 1 - Original (Time)'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,2,2);
plot(f, S1);
title('Signal 1 - Original (Freq)'); xlabel('Freq (Hz)'); ylabel('|X(f)|');

subplot(3,2,3);
plot((0:N-1)/fs, usb);
title('Signal 1 - USB (Time)'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,2,4);
plot(f, USB1);
title('Signal 1 - USB (Freq)'); xlabel('Freq (Hz)'); ylabel('|X(f)|');

subplot(3,2,5);
plot((0:N-1)/fs, lsb);
title('Signal 1 - LSB (Time)'); xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,2,6);
plot(f, LSB1);
title('Signal 1 - LSB (Freq)'); xlabel('Freq (Hz)'); ylabel('|X(f)|');

% === Combined Modulated & Demodulated Signals ===
figure;

subplot(3,2,1);
plot((0:N-1)/fs, u_t);
title('Combined Modulated Signal (Time)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,2,2);
plot(f, UT);
title('Combined Modulated Signal (Freq)');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');

subplot(3,2,3);
plot((0:N-1)/fs, recovered1);
title('Recovered USB (Time)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,2,4);
plot(f, R1);
title('Recovered USB (Freq)');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');

subplot(3,2,5);
plot((0:N-1)/fs, recovered2);
title('Recovered LSB (Time)');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(3,2,6);
plot(f, R2);
title('Recovered LSB (Freq)');
xlabel('Frequency (Hz)'); ylabel('|X(f)|');
