classdef SSB_GUI < matlab.apps.AppBase

    properties (Access = public)
        UIFigure                 matlab.ui.Figure
        DurationEditField        matlab.ui.control.NumericEditField
        DurationEditFieldLabel   matlab.ui.control.Label
        AngleEditField           matlab.ui.control.NumericEditField
        AngleEditFieldLabel      matlab.ui.control.Label
        detlaFreqEditField       matlab.ui.control.NumericEditField
        detlaFreqEditFieldLabel  matlab.ui.control.Label
        SSBButton                matlab.ui.control.Button
        UIAxesTime               matlab.ui.control.UIAxes
        UIAxesFreq               matlab.ui.control.UIAxes
        UIAxesUSB                matlab.ui.control.UIAxes
        UIAxesLSB                matlab.ui.control.UIAxes
    end

    methods (Access = private)

        function createComponents(app)
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 640 480];
            app.UIFigure.Name = 'SSB Modulation App';

            app.SSBButton = uibutton(app.UIFigure, 'push');
            app.SSBButton.Position = [28 21 123 28];
            app.SSBButton.Text = 'SSB';
            app.SSBButton.ButtonPushedFcn = @(src, event) app.SSBButtonPushed();

            app.detlaFreqEditFieldLabel = uilabel(app.UIFigure);
            app.detlaFreqEditFieldLabel.HorizontalAlignment = 'right';
            app.detlaFreqEditFieldLabel.Position = [500 24 62 22];
            app.detlaFreqEditFieldLabel.Text = 'Delta Freq.';

            app.detlaFreqEditField = uieditfield(app.UIFigure, 'numeric');
            app.detlaFreqEditField.Position = [577 21 52 27];
            app.detlaFreqEditField.Value = 0;

            app.AngleEditFieldLabel = uilabel(app.UIFigure);
            app.AngleEditFieldLabel.HorizontalAlignment = 'right';
            app.AngleEditFieldLabel.Position = [385 24 39 22];
            app.AngleEditFieldLabel.Text = 'Angle';

            app.AngleEditField = uieditfield(app.UIFigure, 'numeric');
            app.AngleEditField.Position = [439 21 52 27];
            app.AngleEditField.Value = 0;

            app.DurationEditFieldLabel = uilabel(app.UIFigure);
            app.DurationEditFieldLabel.HorizontalAlignment = 'right';
            app.DurationEditFieldLabel.Position = [165 22 50 22];
            app.DurationEditFieldLabel.Text = 'Duration';

            app.DurationEditField = uieditfield(app.UIFigure, 'numeric');
            app.DurationEditField.Position = [230 18 60 30];
            app.DurationEditField.Value = 4;

            app.UIAxesTime = uiaxes(app.UIFigure);
            app.UIAxesTime.Position = [50 300 250 150];
            title(app.UIAxesTime, 'Message Signal (Time)');
            xlabel(app.UIAxesTime, 'Time (s)');
            ylabel(app.UIAxesTime, 'Amplitude');

            app.UIAxesFreq = uiaxes(app.UIFigure);
            app.UIAxesFreq.Position = [340 300 250 150];
            title(app.UIAxesFreq, 'Message Signal (Frequency)');
            xlabel(app.UIAxesFreq, 'Frequency (Hz)');
            ylabel(app.UIAxesFreq, '|X(f)|');

            app.UIAxesUSB = uiaxes(app.UIFigure);
            app.UIAxesUSB.Position = [50 130 250 150];
            title(app.UIAxesUSB, 'USB (Frequency)');
            xlabel(app.UIAxesUSB, 'Frequency (Hz)');
            ylabel(app.UIAxesUSB, '|X_{USB}(f)|');

            app.UIAxesLSB = uiaxes(app.UIFigure);
            app.UIAxesLSB.Position = [340 130 250 150];
            title(app.UIAxesLSB, 'LSB (Frequency)');
            xlabel(app.UIAxesLSB, 'Frequency (Hz)');
            ylabel(app.UIAxesLSB, '|X_{LSB}(f)|');

            app.UIFigure.Visible = 'on';
        end

        function SSBButtonPushed(app)
            duration = app.DurationEditField.Value;
            phi_deg = app.AngleEditField.Value;
            delta_f = app.detlaFreqEditField.Value;

            Fs_audio = 44100;
            fs = 500000;
            fc = 100000;
            phi = deg2rad(phi_deg);

            recObj = audiorecorder(Fs_audio, 16, 1);
            disp('Recording Signal...');
            recordblocking(recObj, duration);
            signal_1 = getaudiodata(recObj);

            disp('Playing Original Signal');
            sound(signal_1, Fs_audio);
            pause(duration + 0.5);

            signal_1 = resample(signal_1, fs, Fs_audio);
            usb = ssbmod_custom(signal_1, fc, fs, 'upper');
            lsb = ssbmod_custom(signal_1, fc, fs, 'lower');
            u_t = usb + lsb;

            recovered1 = ssb_demodulate(usb, fc, fs, 'usb', phi, delta_f);
            recovered2 = ssb_demodulate(lsb, fc, fs, 'lsb', phi, delta_f);

            recovered1_audio = resample(recovered1, Fs_audio, fs);
            recovered2_audio = resample(recovered2, Fs_audio, fs);
            recovered1_audio = recovered1_audio / max(abs(recovered1_audio));
            recovered2_audio = recovered2_audio / max(abs(recovered2_audio));

            disp('Playing Recovered USB');
            sound(recovered1_audio, Fs_audio);
            pause(length(recovered1_audio)/Fs_audio + 0.5);

            disp('Playing Recovered LSB');
            sound(recovered2_audio, Fs_audio);
            pause(duration + 0.5);

            t_sig = (0:length(signal_1)-1)/fs;
            plot(app.UIAxesTime, t_sig, signal_1);

            N = length(signal_1);
            f = (-N/2:N/2-1)*(fs/N);
            X_f = fftshift(abs(fft(signal_1, N)));
            plot(app.UIAxesFreq, f, X_f);

            plot(app.UIAxesUSB, f, fftshift(abs(fft(usb, N))));
            plot(app.UIAxesLSB, f, fftshift(abs(fft(lsb, N))));

            plotResults(signal_1, usb, lsb, u_t, recovered1, recovered2, fs);
        end
    end

    methods (Access = public)
        function app = SSB_GUI
            createComponents(app)
            registerApp(app, app.UIFigure)
            if nargout == 0
                clear app
            end
        end

        function delete(app)
            delete(app.UIFigure)
        end
    end
end

% ==================== Helper Functions ====================

function x_hilbert = hilbert_transform(x)
    N = length(x);
    X = fft(x);
    H = zeros(size(X));
    H(1) = 1;
    if mod(N, 2) == 0
        H(2:N/2) = 2; H(N/2+1) = 1;
    else
        H(2:(N+1)/2) = 2;
    end
    x_hilbert = ifft(X .* H);
end

function y = ssbmod_custom(x, fc, fs, sideband)
    t = (0:length(x)-1)' / fs;
    x_analytic = hilbert_transform(x);
    if strcmpi(sideband, 'upper')
        y = real(x_analytic .* exp(1j*2*pi*fc*t));
    elseif strcmpi(sideband, 'lower')
        y = real(x_analytic .* exp(-1j*2*pi*fc*t));
    else
        error('sideband must be ''upper'' or ''lower''');
    end
end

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
    [b, a] = butter(8, 15000/(fs/2));
    x_rec = filter(b, a, demod);
end

function plotResults(signal_1, u_t, recovered1, recovered2, fs)
    N = length(signal_1);
    f = (-N/2:N/2-1)*(fs/N);

    figure;
    subplot(3,2,1); plot((0:N-1)/fs, u_t); title('Combined (Time)'); xlabel('Time (s)');
    subplot(3,2,2); plot(f, fftshift(abs(fft(u_t, N)))); title('Combined (Freq)'); xlabel('Hz');
    subplot(3,2,3); plot((0:N-1)/fs, recovered1); title('Recovered USB (Time)'); xlabel('Time (s)');
    subplot(3,2,4); plot(f, fftshift(abs(fft(recovered1, N)))); title('Recovered USB (Freq)'); xlabel('Hz');
    subplot(3,2,5); plot((0:N-1)/fs, recovered2); title('Recovered LSB (Time)'); xlabel('Time (s)');
    subplot(3,2,6); plot(f, fftshift(abs(fft(recovered2, N)))); title('Recovered LSB (Freq)'); xlabel('Hz');
end
