clc; clear; close all;

%% =======================
% PARTICIPANTS AND FILES
%% =======================
participants = {'PO1','PO2'};

% Files (update with your actual filenames)
uniFiles = {'PO1_MVC1_left.mat','PO2_MVC1_left.mat'};
biFiles  = {'PO2_MVC1_bilateral.mat','PO2_MVC1_bilateral.mat'};

% MVC windows per participant
MVC.PO1.uni = [24475 30497];  
MVC.PO1.bi  = [12734 28453];

MVC.PO2.uni = [11727 20652];  
MVC.PO2.bi  = [11804 20432];

% Folder containing all files
dataFolder = 'C:\Users\Aloshious\Downloads\Data_Group_4_P02\P02\left';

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
    
    % Bandpass filter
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
title('Right RF Mean RMS EMG per Participant');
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

%%
figure('Color','w'); hold on;

bar(RMS_mean,'grouped');
xlabel('Participant');
ylabel('Mean EMG RMS Amplitude (\muV)');
set(gca,'XTickLabel',participants);
legend('Unilateral','Bilateral');
title('Left RF Mean EMG RMS During MVC');
grid on;

%% figure

hold on;
plot(left.Force_signal_left);
