% Draw the simulation 3 graphs from the saved results file (fast, no reconstructions).
% Run sim3_faulty_electrode.m first; it creates the results file.

here = fileparts(mfilename('fullpath'));
infile = fullfile(here, '..', 'data', 'processed', 'sim3_faulty_electrode.csv');
R = dlmread(infile, ',', 1, 0);   % skip the header line
% columns: case, bad_electrode, level, current_fraction, err_mean, err_std, blob_r_mean, blob_r_std, n_repeat

level_names = {'100%', '90%', '70%', '50%', 'disc.'};
case_names  = {'near', 'middle', 'far'};
markers     = {'o-', 's-', 'd-'};
n_rep = R(1, 9);

fig = figure('Position', [100 100 1100 420]);
subplot(1, 2, 1); hold on;
for c = 1:3
  rows = R(:,1) == c;
  errorbar(R(rows,3), R(rows,5), R(rows,6), markers{c});
end
set(gca, 'xtick', 1:5, 'xticklabel', level_names); xlim([0.5 5.5]);
xlabel('Current that gets through the bad electrode'); ylabel('Position error (average)');
legend(case_names, 'Location', 'northwest'); grid on;
title(sprintf('Position error, %d tries each', n_rep));

subplot(1, 2, 2); hold on;
for c = 1:3
  rows = R(:,1) == c;
  errorbar(R(rows,3), R(rows,7), R(rows,8), markers{c});
end
plot([0.5 5.5], [0.15 0.15], 'k--');
set(gca, 'xtick', 1:5, 'xticklabel', level_names); xlim([0.5 5.5]);
xlabel('Current that gets through the bad electrode'); ylabel('Blob radius (average)');
legend([case_names, {'true radius'}], 'Location', 'northwest'); grid on;
title(sprintf('Blob size, %d tries each', n_rep));

figfile = fullfile(here, '..', 'figures', 'sim3_faulty_electrode.png');
print(fig, figfile, '-dpng', '-r150');
fprintf('Saved: %s\n', figfile);
