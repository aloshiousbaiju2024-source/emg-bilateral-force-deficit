clc; clear; close all;
    
%% =======================
% BASE DIRECTORY
%% =======================
baseDir = 'C:\Users\Aloshious\Desktop\FAU\EMG_Data';

participants = {'PO1','PO2'};
folders      = {'po1','po2'};

%% =======================
% LOOP THROUGH po1 & po2
%% =======================
for p = 1:length(participants)

    pid = participants{p};
    dataFolder = fullfile(baseDir, folders{p});

    % Load EMG data
    uni = load(fullfile(dataFolder,[pid 'MVC1_right.mat']));
    bi  = load(fullfile(dataFolder,[pid 'MVC1_bilateral.mat']));

    EMG_uni = uni.EMG_signal_RFright;
    EMG_bi  = bi.EMG_signal_RFright;
    fsamp   = uni.fsamp;

    % ---- YOUR EMG PROCESSING CODE HERE ----
    fprintf('Loaded data for %s successfully\n', pid);

end
