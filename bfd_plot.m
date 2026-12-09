clc; clear all;

%% =========================
%% PARTICIPANT 1 (PO1)
%% =========================
load('PO1_MVC2_bilateral.mat'); 
F_bi = Force_signal_left + Force_signal_right;
idx1 = 9916; idx2 = 21174;
P1_bi = max(abs(F_bi(idx1:idx2)));

load('PO1_MVC1_left.mat'); F_left_uni = Force_signal_left;
load('PO1_MVC3_right.mat'); F_right_uni = Force_signal_right;
idxL1 = 20605; idxL2 = 30617;
idxR1 = 16076; idxR2 = 26612;
P1_uni = max(abs(F_left_uni(idxL1:idxL2))) + max(abs(F_right_uni(idxR1:idxR2)));

%% =========================
%% PARTICIPANT 2 (PO2)
%% =========================
load('PO2_MVC1_bilateral.mat'); 
F_bi = Force_signal_left + Force_signal_right;
idx1 = 11824; idx2 = 20406;
P2_bi = max(abs(F_bi(idx1:idx2)));

load('PO2_MVC2_left.mat'); F_left_uni = Force_signal_left;
load('PO2_MVC2_right.mat'); F_right_uni = Force_signal_right;
idxL1 = 10381; idxL2 = 23305;
idxR1 = 11433; idxR2 = 24900;
P2_uni = max(abs(F_left_uni(idxL1:idxL2))) + max(abs(F_right_uni(idxR1:idxR2)));

%% =========================
%% BFD percentages
%% =========================
forces = [P1_uni P1_bi; P2_uni P2_bi];      % 2x2 matrix: rows = participants
BFD_pct = [(P1_uni - P1_bi)/P1_uni*100, (P2_uni - P2_bi)/P2_uni*100];
colors = {'b','r'};                          % participant colors

%% =========================
%% Minimal compact plot with zoom
%% =========================
x = [1 2];
conditions = {'Unilateral (L+R)', 'Bilateral'};

figure; hold on;

for i = 1:2
    plot(x, forces(i,:), '-o', 'LineWidth', 2, 'MarkerSize', 8, 'Color', colors{i});
    text(2, forces(i,2) + max(forces(:))*0.02, sprintf('%.1f%%', BFD_pct(i)), ...
        'FontSize', 10, 'FontWeight', 'bold', 'Color', colors{i}, 'HorizontalAlignment','center');
end

xticks(x); xticklabels(conditions)
ylabel('Peak Force (N)'); xlabel('Condition')
title('Bilateral Force Deficit')
legend({'Participant 1','Participant 2'}, 'Location','best')
grid on

% ====== Zoom settings ======
ylim([0 max(forces(:))*1.3]);  % increase factor to zoom out, decrease to zoom in
xlim([0.5 2.5]);               % optional: padding around x-axis

hold off
%%
saveas(gcf, 'BFD_plot.png')   % saves the current figure as a PNG
