% Simulation 2: how accurately does the software find the plastic,
% and does it depend on where the plastic is?
% Each position is tested N_REPEAT times with different random noise,
% and the results are averaged, so one lucky or unlucky noise pattern
% does not decide the answer.
% Nahom Zeray - EIT thesis
% Run with F5. Takes a little longer than before (9 positions x 20 repeats).
% Needs check_same_electrodes.m in the same folder.

% --- Load EIDORS ---------------------------------------------------------
run('C:/Users/User/Desktop/EIT(official)/eidors-v3.12-ng/eidors/startup.m');

% --- The tank and fixed settings (same for every position) --------------
imdl = mk_common_model('c2c2', 8);
imdl.hyperparameter.value = 0.03;   % smoothing knob, kept the same for every test
fmdl = imdl.fwd_model;

% "Real world" tank: a FINER mesh than the software's, so the two sides do not
% share the same triangles (avoids the "inverse crime", see decision log).
fmdl_fine = getfield(mk_common_model('d2c2', 8), 'fwd_model');
check_same_electrodes(fmdl, fmdl_fine);
img_h_fine = mk_image(fmdl_fine, 1);   % empty tank, real world
vh = fwd_solve(img_h_fine);            % its 40 voltages
img_h = mk_image(imdl, 1);             % software's empty tank (used for drawing only)

r_obj = 0.15;                       % size of the plastic coin
noise_level = 0.02;                 % same noise as simulation 1
N_REPEAT = 20;                      % tries per position, each with new noise

% --- The positions to test ----------------------------------------------
% Centre, then 4 steps out toward an electrode (0 deg),
% and 4 steps out toward the gap between two electrodes (22.5 deg).
dists  = [0.2 0.4 0.6 0.75];
angles = [0 22.5];
pos = [0 0];
for a = angles
  for d = dists
    pos(end+1,:) = d * [cosd(a) sind(a)];
  end
end
n = size(pos, 1);

% --- Facts about the triangles, needed to measure the blob --------------
ctr  = interp_mesh(fmdl);        % centre point of every triangle
area = get_elem_volume(fmdl);    % area of every triangle

err_all = zeros(n, N_REPEAT);    % position error of every try
rad_all = zeros(n, N_REPEAT);    % blob radius of every try
t = linspace(0, 2*pi, 50);

fig_img = figure;
for k = 1:n
  x0 = pos(k,1);  y0 = pos(k,2);

  % 1. Hide the plastic at this position ("after" tank), and make its voltages
  img_i = img_h_fine;                                    % coin is made on the FINE tank
  sel = @(x,y,z) (x-x0).^2 + (y-y0).^2 < r_obj^2;
  img_i.elem_data = 1 - 0.99*elem_select(fmdl_fine, sel);
  vi_clean = fwd_solve(img_i);

  for j = 1:N_REPEAT
    % 2. Add a new random noise pattern for this try
    randn('state', 1000*k + j);
    vi = vi_clean;
    vi.meas = vi_clean.meas + noise_level * randn(size(vi_clean.meas));

    % 3. Software guesses the image from voltages only
    img_rec = inv_solve(imdl, vh, vi);
    d = img_rec.elem_data;
    if max(d) > -min(d), d = -d; end   % make the plastic the negative side

    % 4. Measure the blob: triangles that changed at least half as much as the strongest one
    blob = d <= 0.5 * min(d);
    w  = area(blob);
    xf = sum(ctr(blob,1) .* w) / sum(w);   % blob centre, x
    yf = sum(ctr(blob,2) .* w) / sum(w);   % blob centre, y
    err_all(k,j) = hypot(xf - x0, yf - y0);   % position error
    rad_all(k,j) = sqrt(sum(w) / pi);         % blob size (radius of a circle with the same area)

    % 5. Draw only the first try of each position
    if j == 1
      figure(fig_img);
      subplot(3, 3, k);
      show_fem(img_rec); hold on;
      plot(x0 + r_obj*cos(t), y0 + r_obj*sin(t), 'm-', 'LineWidth', 3);   % true coin (magenta circle)
      plot(xf, yf, 'm+', 'MarkerSize', 14, 'LineWidth', 3);               % blob centre (magenta +)
      title(sprintf('dist %.2f', hypot(x0, y0)));
      axis off;
    end
  end
end

% --- Average over the repeats --------------------------------------------
err_mean = mean(err_all, 2);   err_std = std(err_all, 0, 2);
rad_mean = mean(rad_all, 2);   rad_std = std(rad_all, 0, 2);
dist  = hypot(pos(:,1), pos(:,2));
angle = atan2(pos(:,2), pos(:,1)) * 180/pi;

% --- Print the results table --------------------------------------------
fprintf('\nTrue radius %.2f, knob %.2f, noise %.2f, %d tries per position\n', ...
        r_obj, 0.03, noise_level, N_REPEAT);
fprintf(' dist  angle   err_mean  err_std   blob_r_mean  blob_r_std\n');
for k = 1:n
  fprintf(' %.2f  %5.1f    %.3f     %.3f      %.3f        %.3f\n', ...
          dist(k), angle(k), err_mean(k), err_std(k), rad_mean(k), rad_std(k));
end

% --- Save the table for the report --------------------------------------
here = fileparts(mfilename('fullpath'));
outfile = fullfile(here, '..', 'data', 'processed', 'sim2_position_error.csv');
fid = fopen(outfile, 'w');
fprintf(fid, 'dist,angle,err_mean,err_std,blob_r_mean,blob_r_std,n_repeat\n');
for k = 1:n
  fprintf(fid, '%.3f,%.1f,%.4f,%.4f,%.4f,%.4f,%d\n', ...
          dist(k), angle(k), err_mean(k), err_std(k), rad_mean(k), rad_std(k), N_REPEAT);
end
fclose(fid);
fprintf('Saved: %s\n', outfile);

figfile = fullfile(here, '..', 'figures', 'sim2_nine_positions.png');
print(fig_img, figfile, '-dpng', '-r120');
fprintf('Saved: %s\n', figfile);

% --- Plot averages, with bars showing the spread between tries ----------
toEl  = [1 2 3 4 5];   % centre + toward an electrode
toGap = [1 6 7 8 9];   % centre + toward a gap
figure;
subplot(1, 2, 1);
errorbar(dist(toEl), err_mean(toEl), err_std(toEl), 'o-'); hold on;
errorbar(dist(toGap), err_mean(toGap), err_std(toGap), 's-');
xlabel('Distance of object from tank centre'); ylabel('Position error (average)');
legend('toward electrode', 'toward gap'); grid on;
title(sprintf('Position error, %d tries each', N_REPEAT));
subplot(1, 2, 2);
errorbar(dist(toEl), rad_mean(toEl), rad_std(toEl), 'o-'); hold on;
errorbar(dist(toGap), rad_mean(toGap), rad_std(toGap), 's-');
plot([0 0.75], [r_obj r_obj], 'k--');
xlabel('Distance of object from tank centre'); ylabel('Blob radius (average)');
legend('toward electrode', 'toward gap', 'true radius'); grid on;
title(sprintf('Blob size, %d tries each', N_REPEAT));
