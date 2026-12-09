% Simulation 3: how much does ONE faulty electrode damage the image,
% and does it matter where the faulty electrode is compared with the coin?
% Nahom Zeray - EIT thesis
% Run with F5. About 300 reconstructions, so it takes a little while.
% Needs check_same_electrodes.m in the same folder.
%
% The story:
%  - First a reference is measured with an EMPTY tank and ALL electrodes good.
%  - Then the coin is put in, but meanwhile ONE electrode has gone bad.
%  - The software is NOT told about the bad electrode. It assumes all 8 are good.
%
% Two kinds of fault (see docs/decision_log.md, 2026-12-08):
%  - Current loss: when the bad electrode injects, only part of the current gets through.
%  - Disconnected: no current through it at all, and readings that use it are junk.

% --- Load EIDORS ---------------------------------------------------------
run('C:/Users/User/Desktop/EIT(official)/eidors-v3.12-ng/eidors/startup.m');

% --- Tank and fixed settings (same as simulation 2) ---------------------
imdl = mk_common_model('c2c2', 8);
imdl.hyperparameter.value = 0.03;
fmdl = imdl.fwd_model;

% "Real world" tank: a FINER mesh than the software's (avoids the "inverse crime").
fmdl_fine = getfield(mk_common_model('d2c2', 8), 'fwd_model');
check_same_electrodes(fmdl, fmdl_fine);
img_h_fine = mk_image(fmdl_fine, 1);
vh = fwd_solve(img_h_fine);         % reference: empty tank, all electrodes good
img_h = mk_image(imdl, 1);          % software's empty tank (used for drawing only)

r_obj = 0.15;  noise_level = 0.02;  N_REPEAT = 20;

% --- The coin: one fixed place ------------------------------------------
x0 = 0.5;  y0 = 0;                  % halfway out, toward the electrode on the right
img_i = img_h_fine;                 % coin is made on the FINE tank
sel = @(x,y,z) (x-x0).^2 + (y-y0).^2 < r_obj^2;
img_i.elem_data = 1 - 0.99*elem_select(fmdl_fine, sel);
vi_clean = fwd_solve(img_i);        % coin in, all electrodes good, no noise

% --- Fault levels --------------------------------------------------------
% Fraction of the current that gets through when the bad electrode injects.
% The last level (NaN) means fully disconnected.
levels = [1 0.9 0.7 0.5 NaN];
level_names = {'100%', '90%', '70%', '50%', 'disconnected'};

% --- Where are the electrodes? Pick near, middle and far from the coin --
n_elec = numel(fmdl.electrode);
elec_angle = zeros(n_elec, 1);
for e = 1:n_elec
  p = mean(fmdl.nodes(fmdl.electrode(e).nodes, :), 1);
  elec_angle(e) = atan2(p(2), p(1)) * 180/pi;
end
coin_angle = atan2(y0, x0) * 180/pi;
gap = abs(mod(elec_angle - coin_angle + 180, 360) - 180);   % angle between coin and each electrode
[~, e_near] = min(gap);
[~, e_far]  = max(gap);
[~, e_mid]  = min(abs(gap - 90));
bad_list   = [e_near e_mid e_far];
case_names = {'near', 'middle', 'far'};
fprintf('\nBad electrode near = %d, middle = %d, far = %d\n', e_near, e_mid, e_far);

% --- Which of the 40 readings use which electrode? ----------------------
% inj(r,e) = 1 if electrode e pushes current during reading r
% mea(r,e) = 1 if electrode e is one of the two measuring electrodes of reading r
n_meas = numel(vh.meas);
inj = zeros(n_meas, n_elec);  mea = zeros(n_meas, n_elec);  r = 0;
for s = 1:numel(fmdl_fine.stimulation)
  sp = full(fmdl_fine.stimulation(s).stim_pattern(:))';
  mp = full(fmdl_fine.stimulation(s).meas_pattern);
  for m = 1:size(mp, 1)
    r = r + 1;
    inj(r,:) = (sp ~= 0);
    mea(r,:) = (mp(m,:) ~= 0);
  end
end
junk_size = mean(abs(vh.meas));     % disconnected readings: random, as big as a normal reading

% --- Facts about the triangles, to measure the blob (same as simulation 2)
ctr  = interp_mesh(fmdl);
area = get_elem_volume(fmdl);

n_case = numel(bad_list);  n_lev = numel(levels);
err_all = zeros(n_case, n_lev, N_REPEAT);
rad_all = zeros(n_case, n_lev, N_REPEAT);
t = linspace(0, 2*pi, 50);

fig_img = figure('Position', [50 50 1300 750]);
for c = 1:n_case
  e = bad_list(c);
  uses_inj = inj(:, e) == 1;
  uses_mea = mea(:, e) == 1;
  for L = 1:n_lev
    for j = 1:N_REPEAT
      randn('state', 10000*c + 100*L + j);   % its own repeatable random numbers

      % 1. Spoil the readings that use the bad electrode
      v = vi_clean.meas;
      if ~isnan(levels(L))
        v(uses_inj) = levels(L) * v(uses_inj);           % only part of the current gets through
      else
        v(uses_inj) = 0;                                  % no current at all
        v(uses_mea) = junk_size * randn(sum(uses_mea), 1);% floating input reads junk
      end

      % 2. Add the usual noise
      vi = vi_clean;
      vi.meas = v + noise_level * randn(size(v));

      % 3. Software guesses, assuming all electrodes are good
      img_rec = inv_solve(imdl, vh, vi);
      d = img_rec.elem_data;
      if max(d) > -min(d), d = -d; end

      % 4. Measure the blob (same rule as simulation 2)
      blob = d <= 0.5 * min(d);
      w  = area(blob);
      xf = sum(ctr(blob,1) .* w) / sum(w);
      yf = sum(ctr(blob,2) .* w) / sum(w);
      err_all(c, L, j) = hypot(xf - x0, yf - y0);
      rad_all(c, L, j) = sqrt(sum(w) / pi);

      % 5. Draw the first try of each case and level
      if j == 1
        figure(fig_img);
        subplot(n_case, n_lev, (c-1)*n_lev + L);
        show_fem(img_rec); hold on;
        plot(x0 + r_obj*cos(t), y0 + r_obj*sin(t), 'm-', 'LineWidth', 3);   % true coin
        plot(xf, yf, 'm+', 'MarkerSize', 14, 'LineWidth', 3);               % blob centre
        pe = mean(fmdl.nodes(fmdl.electrode(e).nodes, :), 1);
        plot(pe(1), pe(2), 'rx', 'MarkerSize', 16, 'LineWidth', 4);         % bad electrode (red x)
        title(sprintf('%s, %s', case_names{c}, level_names{L}));
        axis off;
      end
    end
  end
end

% --- Average the 20 tries ------------------------------------------------
err_mean = mean(err_all, 3);  err_std = std(err_all, 0, 3);
rad_mean = mean(rad_all, 3);  rad_std = std(rad_all, 0, 3);

fprintf('\nCoin at (%.2f, %.2f), radius %.2f, knob 0.03, noise %.2f, %d tries each\n', ...
        x0, y0, r_obj, noise_level, N_REPEAT);
fprintf(' case     fault          err_mean  err_std   blob_r_mean  blob_r_std\n');
for c = 1:n_case
  for L = 1:n_lev
    fprintf(' %-7s  %-13s   %.3f     %.3f      %.3f        %.3f\n', case_names{c}, ...
            level_names{L}, err_mean(c,L), err_std(c,L), rad_mean(c,L), rad_std(c,L));
  end
end

% --- Save the table and the images ---------------------------------------
here = fileparts(mfilename('fullpath'));
outfile = fullfile(here, '..', 'data', 'processed', 'sim3_faulty_electrode.csv');
fid = fopen(outfile, 'w');
fprintf(fid, 'case,bad_electrode,level,current_fraction,err_mean,err_std,blob_r_mean,blob_r_std,n_repeat\n');
for c = 1:n_case
  for L = 1:n_lev
    fprintf(fid, '%d,%d,%d,%g,%.4f,%.4f,%.4f,%.4f,%d\n', c, bad_list(c), L, levels(L), ...
            err_mean(c,L), err_std(c,L), rad_mean(c,L), rad_std(c,L), N_REPEAT);
  end
end
fclose(fid);
fprintf('Saved: %s\n', outfile);

figfile = fullfile(here, '..', 'figures', 'sim3_images.png');
print(fig_img, figfile, '-dpng', '-r120');
fprintf('Saved: %s\n', figfile);
fprintf('Now run sim3_plot.m to draw the graphs.\n');
