% Parameters for message a
fs_a = 1e5;
t_a = 0:1/fs_a:3e-3;
fc_a = 1e6;
kf_a = 2e5 * pi;

% Message signal m_a: triangular wave
m_a = 10 * sawtooth(2*pi*1e3*t_a, 0.5);
int_a = cumsum(m_a) / fs_a;

% FM Modulated signal M_a
M_a = cos(2*pi*fc_a*t_a + kf_a*int_a);  % fixed misplaced '+'

% Parameters for message b
fs_b = 1e8;
t_b = 0:1/fs_b:5e-6;  % assuming 5 microseconds as similar time range

fc_b = 1e8;
kf_b = 2e6 * pi;

% Message signal m_b: square wave
m_b = 10 * square(2*pi*5e5*t_b);  % fixed function call and spacing
int_m_b = cumsum(m_b) / fs_b;

% FM Modulated signal s_b
s_b = cos(2*pi*fc_b*t_b + kf_b*int_m_b);  % fixed typo in variable name

% Plotting
figure;
subplot(2,1,1);
plot(t_a*1e3, M_a);  % in milliseconds
xlabel('Time (ms)');
ylabel('M_a');
title('FM Signal M_a');

subplot(2,1,2);
plot(t_b*1e6, s_b);  % in microseconds
xlabel('Time (μs)');
ylabel('s_b');
title('FM Signal s_b');
