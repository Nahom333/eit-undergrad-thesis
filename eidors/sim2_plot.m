% Draw the simulation 2 graphs from the saved results file.
% No reconstructions are redone, so this is fast.
% Run sim2_position_error.m first; it creates the results file.

here = fileparts(mfilename('fullpath'));
infile = fullfile(here, '..', 'data', 'processed', 'sim2_position_error.csv');
R = dlmread(infile, ',', 1, 0);   % skip the header line
% columns: dist, angle, err_mean, err_std, blob_r_mean, blob_r_std, n_repeat

dist = R(:,1);  err_mean = R(:,3);  err_std = R(:,4);
rad_mean = R(:,5);  rad_std = R(:,6);  n_rep = R(1,7);
r_obj = 0.15;

toEl  = [1 2 3 4 5];   % centre + toward an electrode
toGap = [1 6 7 8 9];   % centre + toward a gap

fig = figure('Position', [100 100 1100 420]);
subplot(1, 2, 1);
errorbar(dist(toEl), err_mean(toEl), err_std(toEl), 'o-'); hold on;
errorbar(dist(toGap), err_mean(toGap), err_std(toGap), 's-');
xlabel('Distance of object from tank centre'); ylabel('Position error (average)');
legend('toward electrode', 'toward gap'); grid on;
title(sprintf('Position error, %d tries each', n_rep));

subplot(1, 2, 2);
errorbar(dist(toEl), rad_mean(toEl), rad_std(toEl), 'o-'); hold on;
errorbar(dist(toGap), rad_mean(toGap), rad_std(toGap), 's-');
plot([0 0.75], [r_obj r_obj], 'k--');
xlabel('Distance of object from tank centre'); ylabel('Blob radius (average)');
legend('toward electrode', 'toward gap', 'true radius'); grid on;
title(sprintf('Blob size, %d tries each', n_rep));

figfile = fullfile(here, '..', 'figures', 'sim2_position_error.png');
print(fig, figfile, '-dpng', '-r150');
fprintf('Saved: %s\n', figfile);
