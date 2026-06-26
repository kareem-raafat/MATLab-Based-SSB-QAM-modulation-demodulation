close all;

% parmeters
Fs_audio = 44100;        
fs = 500000;          % nyquit criterion 2*fc atleast 
fc = 100000;          
duration = 3;   

% Phase and frequency error simulation
phi = deg2rad(0);        % Phase error in radians 
delta_f = 0;            % Frequency offset in Hz 


recObj = audiorecorder(Fs_audio,16,1);

% --- Record Audio 1 ---
disp('Recording Signal 1 (In-phase)...');
recordblocking(recObj, duration);
audio1 = getaudiodata(recObj);

pause(2);

% --- Record Audio 2 ---
disp('Recording Signal 2 (Quadrature)...');
recordblocking(recObj, duration);
audio2 = getaudiodata(recObj);

% --- Playback original ---
disp('Playing Original Signal 1');
sound(audio1, Fs_audio);
pause(duration + 0.5);
disp('Playing Original Signal 2');
sound(audio2, Fs_audio);
pause(duration + 0.5);

% --- Resample to modulation rate ---
audio1 = resample(audio1, fs, Fs_audio);
audio2 = resample(audio2, fs, Fs_audio);
t = (0:length(audio1)-1)/fs;

% --- Normalize & remove DC ---
audio1 = audio1 - mean(audio1);
audio2 = audio2 - mean(audio2);

% ---QAM Modulation ---
qam_mod = audio1 .* cos(2*pi*fc*t)' +  audio2 .* sin(2*pi*fc*t)';

% --- QAM Demodulation ---
I_demod = qam_mod .* cos(2*pi*(fc + delta_f)*t + phi)';  
Q_demod = qam_mod .* sin(2*pi*(fc + delta_f)*t + phi)';

    
% --- Low-pass filter to remove double-frequency terms ---
[b, a] = butter(8, 7000/(fs/2)); % 7kHz cutoff (suitable for voice)
I_rec = filter(b, a, 2 * I_demod); % Factor of 2 for demodulation gain
Q_rec = filter(b, a, 2 * Q_demod);

% --- Resample back to audio rate ---
audio1_rec = resample(I_rec, Fs_audio, fs);
audio2_rec = resample(Q_rec, Fs_audio, fs);

% --- Normalize ---
audio1_rec = audio1_rec / max(abs(audio1_rec));
audio2_rec = audio2_rec / max(abs(audio2_rec));

% --- Playback recovered audio ---
disp('Playing Recovered Signal 1 (In-phase)');
sound(audio1_rec, Fs_audio);
pause(duration + 0.5);
disp('Playing Recovered Signal 2 (Quadrature)');
sound(audio2_rec, Fs_audio);
pause(duration + 0.5);

% --- Frequency vector function ---
fft_plot = @(x, Fs) deal( ...
    linspace(-Fs/2, Fs/2, length(x)), ...
    abs(fftshift(fft(x))) / length(x) ...
);

% --- Time & Frequency of Original Signals ---
figure;
subplot(2,2,1);
plot((0:length(audio1)-1)/fs, audio1);
title('Original Signal 1 (I) - Time');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,2,2);
[f1, X1] = fft_plot(audio1, fs);
plot(f1, X1);
title('Original Signal 1 (I) - Frequency');
xlabel('Frequency (Hz)'); ylabel('Magnitude');

subplot(2,2,3);
plot((0:length(audio2)-1)/fs, audio2);
title('Original Signal 2 (Q) - Time');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,2,4);
[f2, X2] = fft_plot(audio2, fs);
plot(f2, X2);
title('Original Signal 2 (Q) - Frequency');
xlabel('Frequency (Hz)'); ylabel('Magnitude');

% --- QAM Modulated Signal ---
figure;
subplot(2,1,1);
plot((0:length(qam_mod)-1)/fs, qam_mod);
title('QAM Modulated Signal - Time');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,1,2);
[f3, X3] = fft_plot(qam_mod, fs);
plot(f3, X3);
title('QAM Modulated Signal - Frequency');
xlabel('Frequency (Hz)'); ylabel('Magnitude');

% --- Recovered Signals ---
figure;

subplot(2,2,1);
plot((0:length(I_rec)-1)/fs, I_rec);
title('Recovered Signal 1 (I) - Time');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,2,2);
[f4, X4] = fft_plot(I_rec, fs);
plot(f4, X4);
title('Recovered Signal 1 (I) - Frequency');
xlabel('Frequency (Hz)'); ylabel('Magnitude');

subplot(2,2,3);
plot((0:length(Q_rec)-1)/fs, Q_rec);
title('Recovered Signal 2 (Q) - Time');
xlabel('Time (s)'); ylabel('Amplitude');

subplot(2,2,4);
[f5, X5] = fft_plot(Q_rec, fs);
plot(f5, X5);
title('Recovered Signal 2 (Q) - Frequency');
xlabel('Frequency (Hz)'); ylabel('Magnitude');
