clc; clear; close all;

%% =======================
% PARTICIPANTS AND FILES
%% =======================
participants = {'PO1','PO2'};

% Files
uniFiles = {'PO1_MVC3_left.mat','PO2_MVC3_left.mat'};
biFiles  = {'PO1_MVC3_bilateral.mat','PO2_MVC3_bilateral.mat'};

% MVC windows per participant
MVC.PO1.uni = [11664 21816];
MVC.PO1.bi  = [13739 23767];

MVC.PO2.uni = [12010 28333];
MVC.PO2.bi  = [9456 23400];

% Folder containing all files
dataFolder = 'C:\Users\Aloshious\Downloads\Data_Group_4_P02\P02\left3';

% Preallocate mean RMS storage
RMS_mean = zeros(length(participants), 2);  % column 1 = Uni, column 2 = Bi

%% =======================
% LOOP THROUGH PARTICIPANTS
%% =======================
for p = 1:length(participants)
    
    pid = participants{p};
    
    % Load EMG
    uniData = load(fullfile(dataFolder, uniFiles{p}));
    biData  = load(fullfile(dataFolder, biFiles{p}));
    
    EMG_uni = uniData.EMG_signal_RFleft;
    EMG_bi  = biData.EMG_signal_RFleft;
    fsamp   = uniData.fsamp;
    
    % MVC windows
    idx1_uni = MVC.(pid).uni(1);
    idx2_uni = MVC.(pid).uni(2);
    idx1_bi  = MVC.(pid).bi(1);
    idx2_bi  = MVC.(pid).bi(2);
    
    %% =======================
    % NOTCH FILTER (50 Hz)
    %% =======================
    EMG_uni = notch_EMG(EMG_uni, fsamp, 50);
    EMG_bi  = notch_EMG(EMG_bi,  fsamp, 50);
    
    %% =======================
    % BANDPASS FILTER
    %% =======================
    EMG_uni_f = bandpass_EMG(EMG_uni,[30 600],4,fsamp);
    EMG_bi_f  = bandpass_EMG(EMG_bi ,[30 600],4,fsamp);
    
    % Extract MVC window
    EMG_uni_MVC = EMG_uni_f(:, idx1_uni:idx2_uni);
    EMG_bi_MVC  = EMG_bi_f(:,  idx1_bi:idx2_bi);
    
    % Compute mean RMS per participant
    RMS_mean(p,1) = mean(rms(EMG_uni_MVC,2));  % Unilateral
    RMS_mean(p,2) = mean(rms(EMG_bi_MVC,2));   % Bilateral
    
end

%% =======================
% PLOT MEAN RMS PER PARTICIPANT
%% =======================
figure('Color','w'); hold on;

bar(RMS_mean,'grouped');  % grouped bars
xlabel('Participant');
ylabel('Mean RMS EMG (\muV)');
set(gca,'XTickLabel',participants);
legend('Unilateral','Bilateral');
title('Left RF Mean RMS EMG per Participant');
grid on;

% Add numerical labels on top of bars
for p = 1:length(participants)
    text(p-0.15, RMS_mean(p,1)*1.02, sprintf('%.2f', RMS_mean(p,1)), 'FontWeight','bold');
    text(p+0.15, RMS_mean(p,2)*1.02, sprintf('%.2f', RMS_mean(p,2)), 'FontWeight','bold');
end

%% =======================
% BANDPASS FILTER FUNCTION
%% =======================
function filtered_EMG = bandpass_EMG(EMG, freq, order, fsamp)
    [b,a] = butter(order,freq/(fsamp/2),'bandpass');
    filtered_EMG = filtfilt(b,a,double(EMG)')';
end

%% =======================
% NOTCH FILTER FUNCTION
%% =======================
function filtered_EMG = notch_EMG(EMG, fsamp, f0)
    d = designfilt('bandstopiir', ...
        'FilterOrder',2, ...
        'HalfPowerFrequency1',f0-1, ...
        'HalfPowerFrequency2',f0+1, ...
        'DesignMethod','butter', ...
        'SampleRate',fsamp);

    filtered_EMG = filtfilt(d, double(EMG)')';
end
