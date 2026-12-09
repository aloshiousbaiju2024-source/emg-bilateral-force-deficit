clc; clear; close all;

%% =======================
% LOAD DATA
%% =======================

data1 =load('po1_MVC1_right.mat');
uni = data1.EMG_signal_RFright;
%%

data = load('po2_MVC1_right.mat');
bi = data.EMG_signal_RFright;

%%


fsamp = data1.fsamp; 

Force_uni = data1.Force_signal_right;   % rectus femoris force
Force_bi  = data.Force_signal_right;

%% =======================
% VISUAL CHECK
%% =======================
figure;
subplot(2,1,1)
plot(Force_uni)
title('Unilateral RF Force')
xlabel('Samples'); ylabel('Force')

subplot(2,1,2)
plot(Force_bi)
title('Bilateral RF Force')
xlabel('Samples'); ylabel('Force')

%% =======================
% FIND MVC WINDOW (500 ms HIGHEST MEAN FORCE)
%% =======================
winLength = round(0.5 * fsamp);

[idx1_uni, idx2_uni] = findMVCwindow(Force_uni, winLength);
[idx1_bi,  idx2_bi ] = findMVCwindow(Force_bi,  winLength);

%%
% Unilateral MVC window (replace with your chosen samples)
idx1_uni = 31629;  
idx2_uni = 41917;  

% Bilateral MVC window (replace with your chosen samples)
idx1_bi = 12714;   
idx2_bi = 26693;   

%% =======================
% MVC FORCE VALUES
%% =======================
MVC_uni = mean(Force_uni(idx1_uni:idx2_uni));
MVC_bi  = mean(Force_bi(idx1_bi:idx2_bi));

%% =======================
% FORCE CHANGE METRICS
%% =======================
% Absolute difference
delta_force = MVC_bi - MVC_uni;

% Percentage change (RECOMMENDED)
percent_change_force = ((MVC_bi - MVC_uni) / MVC_uni) * 100;

% Bilateral force ratio
force_ratio = MVC_bi / MVC_uni;

%% =======================
% DISPLAY RESULTS
%% =======================
fprintf('Unilateral MVC force: %.2f N\n', MVC_uni);
fprintf('Bilateral MVC force : %.2f N\n', MVC_bi);
fprintf('Absolute change     : %.2f N\n', delta_force);
fprintf('Percent change      : %.2f %%\n', percent_change_force);
fprintf('Force ratio (Bi/Uni): %.3f\n', force_ratio);

%% =======================
% VISUAL CONFIRMATION
%% =======================
figure; hold on;
plot(Force_uni, 'b')
plot(Force_bi, 'r')
xline(idx1_uni,'b--'); xline(idx2_uni,'b--')
xline(idx1_bi,'r--');  xline(idx2_bi,'r--')
legend('Unilateral','Bilateral')
title('MVC Window Comparison')

%% =======================
% FUNCTIONS
%% =======================
function [idx1, idx2] = findMVCwindow(force, winLength)
    n = length(force);
    meanForce = zeros(n - winLength + 1, 1);

    for i = 1:length(meanForce)
        meanForce(i) = mean(force(i:i+winLength-1));
    end

    [~, idx1] = max(meanForce);
    idx2 = idx1 + winLength - 1;
end

%%
%% =======================
% EMG AMPLITUDE COMPARISON (RMS)
%% =======================

% Extract EMG signals
EMG_uni = data1.EMG_signal_RFright;   % channels x samples
EMG_bi  = bi;                       % already loaded as EMG_signal_RFright

% BANDPASS FILTER EMG (30-600 Hz)
EMG_uni_f = bandpass_EMG(EMG_uni, [30 600], 4, fsamp);
EMG_bi_f  = bandpass_EMG(EMG_bi,  [30 600], 4, fsamp);

% Extract only MVC window
EMG_uni_MVC = EMG_uni_f(:, idx1_uni:idx2_uni);
EMG_bi_MVC  = EMG_bi_f(:,  idx1_bi:idx2_bi);

% Compute RMS per channel
rms_uni_ch = rms(EMG_uni_MVC, 2);
rms_bi_ch  = rms(EMG_bi_MVC, 2);

% Compute difference (uni - bi)
rms_diff = rms_uni_ch - rms_bi_ch;

%% =======================
% PLOT EMG RMS COMPARISON
%% =======================
nCh = size(EMG_uni_MVC,1);
x = 1:nCh;

figure; 
subplot(2,1,1); hold on;
bar(x, [rms_uni_ch rms_bi_ch], 'grouped')  % grouped bar plot
ylabel('RMS EMG (μV)');
xlabel('Channel');
legend('Unilateral','Bilateral');
title('Right RF EMG RMS Amplitude per Channel');

% Overlay difference as line
yyaxis right
plot(x, rms_diff, 'k-o', 'LineWidth', 1.5);
ylabel('RMS Difference (Uni - Bi)');

%% =======================
% Optional: Normalized RMS (%) for visual comparison
%% =======================
RMS_uni_norm = rms_uni_ch ./ max(rms_uni_ch) * 100;
RMS_bi_norm  = rms_bi_ch  ./ max(rms_uni_ch) * 100;

subplot(2,1,2); hold on;
bar(x, [RMS_uni_norm RMS_bi_norm], 'grouped')
ylabel('Normalized RMS (%)');
xlabel('Channel');
legend('Unilateral','Bilateral');
title('Normalized EMG RMS (% of Max Unilateral) per Channel');

%%
%% =======================
% Normalized RMS (%) for visual comparison (FIXED)
%% =======================
RMS_uni_norm = rms_uni_ch ./ max(rms_uni_ch) * 100;
RMS_bi_norm  = rms_bi_ch  ./ max(rms_uni_ch) * 100;

RMS_matrix = [RMS_uni_norm, RMS_bi_norm];  % each column = group

subplot(2,1,2); hold on;
bar(x, RMS_matrix, 'grouped')
ylabel('Normalized RMS (%)');
xlabel('Channel');
legend('Unilateral','Bilateral');
title('Normalized EMG RMS (% of Max Unilateral) per Channel');


%% =======================
% BANDPASS FILTER FUNCTION
%% =======================
function filtered_EMG = bandpass_EMG(EMG, freq, order, fsamp)
    [b,a] = butter(order, freq/(fsamp/2), 'bandpass');
    filtered_EMG = filtfilt(b,a,double(EMG)')';  % filter along columns
end
%%

%% =======================

% Compute RMS across all channels during MVC
RMS_uni = mean(rms(EMG_uni_MVC, 2));
RMS_bi  = mean(rms(EMG_bi_MVC, 2));

% Bar graph
figure('Color','w'); hold on;

bar([1 2], [RMS_uni RMS_bi], 0.5, 'FaceColor',[0.2 0.6 0.8]);
ylabel('Mean RMS EMG (μV)');
set(gca, 'XTick', [1 2], 'XTickLabel', {'Unilateral','Bilateral'});
title('Right RF EMG Mean Amplitude (RMS)');

% Add numerical labels on top of bars
text(1, RMS_uni + 0.02*RMS_uni, sprintf('%.2f', RMS_uni), ...
    'HorizontalAlignment','center','FontWeight','bold');
text(2, RMS_bi + 0.02*RMS_bi, sprintf('%.2f', RMS_bi), ...
    'HorizontalAlignment','center','FontWeight','bold');

% Optional: show difference as line
hold on;
plot([1 2], [RMS_uni RMS_bi], 'k--', 'LineWidth', 1.5);

grid on;

%%
%% figure

hold on;
plot(data1.Force_signal_right);

%% figure

hold on;
plot(data.Force_signal_right);
