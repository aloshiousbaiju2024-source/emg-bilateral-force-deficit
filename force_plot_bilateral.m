clc; clear; close all;

%% =======================
% LOAD FORCE DATA
%% =======================
data1 = load('PO1_MVC1_bilateral.mat');
force1 = data1.Force_signal_right;   % Participant 1

%%

data2 = load('PO2_MVC1_bilateral.mat');
force2 = data2.Force_signal_left;   % Participant 2
%% =======================
% PLOT FORCE SIGNALS
%% =======================
figure('Color','w'); hold on;

plot(force1, 'b', 'LineWidth', 1.5);   % Participant 1 - blue
plot(force2, 'r', 'LineWidth', 1.5);   % Participant 2 - red

xlabel('Samples');
ylabel('Force (N)');
title('Right RF Force Signals - PO1 & PO2');
legend('PO1','PO2');
grid on;
%%
force1 = data1.Force_signal_left;  % Participant 1
force3 = data2.Force_signal_right;  % Participant 2
force2 = data2.Force_signal_left;  % Participant 2

%% =======================
% PLOT PARTICIPANT 1
%% =======================
figure('Color','w');
plot(force1, 'b', 'LineWidth', 2);
xlabel('Samples');
ylabel('Force (N)');
title('Right RF Force - PO1');
grid on;

%% =======================
% PLOT PARTICIPANT 2
%% =======================
figure('Color','w');
plot(force2, 'r', 'LineWidth', 2);
xlabel('Samples');
ylabel('Force (N)');
title('Right RF Force - PO2');
grid on;
