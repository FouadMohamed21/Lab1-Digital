% Parameters
N = 50;          % Number of bits
Fs = 1000;       % Sampling frequency (Hz)
Tb = 1;          % Bit period (seconds)
sps = Fs * Tb;   % Samples per symbol

% Generate N random bits
bits = randi([0 1], 1, N);


% Encoding 
t = (0 : N*sps - 1) / Fs;   % Time vector

% Helper: repeat each bit value for sps samples
nrz = @(vals) repelem(vals, sps);

%% 1. Polar NRZ 
polar_nrz = nrz(2*bits - 1);          % 1 -> +1, 0 -> -1

%% 2. Inverted Polar NRZ 
inv_polar_nrz = -polar_nrz;           % flip signs

%% 3. Polar RZ (Return-to-Zero, pulse for first half of bit) 
polar_rz = zeros(1, N*sps);
for i = 1:N
    idx = (i-1)*sps + 1 : i*sps;
    half = round(sps/2);
    if bits(i) == 1
        polar_rz(idx(1:half)) = 1;
    else
        polar_rz(idx(1:half)) = -1;
    end
end

%% 4. Bipolar NRZ (AMI: 0->0, 1->alternating +1/-1) 
bipolar_nrz = zeros(1, N*sps);
last_sign = 1;
for i = 1:N
    idx = (i-1)*sps + 1 : i*sps;
    if bits(i) == 1
        bipolar_nrz(idx) = last_sign;
        last_sign = -last_sign;
    end
end

%% 5. Bipolar RZ 
bipolar_rz = zeros(1, N*sps);
last_sign2 = 1;
for i = 1:N
    idx = (i-1)*sps + 1 : i*sps;
    half = round(sps/2);
    if bits(i) == 1
        bipolar_rz(idx(1:half)) = last_sign2;
        last_sign2 = -last_sign2;
    end
end

%% 6. Manchester (high-to-low = 1, low-to-high = 0) 
manchester = zeros(1, N*sps);
half = round(sps/2);
for i = 1:N
    idx = (i-1)*sps + 1 : i*sps;
    if bits(i) == 1
        manchester(idx(1:half))   =  1;
        manchester(idx(half+1:end)) = -1;
    else
        manchester(idx(1:half))   = -1;
        manchester(idx(half+1:end)) =  1;
    end
end

%% Plotting all line codes
signals   = {polar_nrz, inv_polar_nrz, polar_rz, bipolar_nrz, bipolar_rz, manchester};
sig_names = {'Polar NRZ', 'Inverted Polar NRZ', 'Polar RZ', ...
             'Bipolar NRZ (AMI)', 'Bipolar RZ', 'Manchester'};

figure('Name','Line Codes - Time Domain','NumberTitle','off','Position',[100 50 900 900]);
for k = 1:6
    subplot(6,1,k);
    plot(t, signals{k}, 'b', 'LineWidth', 1.2);
    title(sig_names{k});
    xlabel('Time (s)'); ylabel('Amplitude');
    ylim([-1.5 1.5]); grid on;
    xlim([0 N*Tb]);
end
sgtitle('Line Codes - Time Domain Waveforms');

%% Power Spectral Density of each code
figure('Name','Line Codes - PSD','NumberTitle','off','Position',[100 50 900 900]);
for k = 1:6
    subplot(6,1,k);
    % pwelch: [pxx, f] = pwelch(x, window, noverlap, nfft, Fs)
    [pxx, f] = pwelch(signals{k}, 256, 128, 1024, Fs, 'onesided');
    plot(f, 10*log10(pxx), 'r', 'LineWidth', 1.2);
    title(['PSD - ' sig_names{k}]);
    xlabel('Frequency (Hz)'); ylabel('Power/Hz (dB)');
    grid on; xlim([0 Fs/2]);
end
sgtitle('Line Codes - Power Spectral Density')
