% Simulation 1: one plastic object in an 8-electrode tank
% Nahom Zeray - EIT thesis
% Run the whole file in Octave (press F5 in the editor, or type: run('01_simulate_and_reconstruct.m'))

% --- Load EIDORS ---------------------------------------------------------
run('C:/Users/User/Desktop/EIT(official)/eidors-v3.12-ng/eidors/startup.m');

% --- Step 1: build the virtual tank -------------------------------------
% Round 2D tank, radius 1, cut into small triangles, 8 electrodes on the edge
imdl = mk_common_model('c2c2', 8);

% --- Step 2: two tanks, "before" and "after" ----------------------------
img_h = mk_image(imdl, 1);   % empty tank: all water (conductivity 1)
img_i = img_h;               % copy, the plastic goes in here

% --- Step 3: hide the plastic object ------------------------------------
% A small circle: centre (x0, y0), radius r. Change these to move the object.
x0 = 0.5;  y0 = 0.3;  r = 0.15;
sel = @(x,y,z) (x-x0).^2 + (y-y0).^2 < r^2;          % "is this point on the coin?"
img_i.elem_data = 1 - 0.99*elem_select(img_i.fwd_model, sel);   % inside = 0.01 (plastic), outside = 1 (water)

figure; show_fem(img_i); title('True object');

% --- Step 4: forward problem (the "real world" makes the voltages) ------
vh = fwd_solve(img_h);   % 40 voltages, empty tank
vi = fwd_solve(img_i);   % 40 voltages, with plastic

% --- Step 5: add noise, as real op-amps would --------------------------
randn('state', 1);                    % fixed seed, so every run gives the same noise
noise_level = 0.02;
vi_n = vi;
vi_n.meas = vi.meas + noise_level * randn(size(vi.meas));

% --- Step 6: inverse problem with three smoothing knob values -----------
% The software only gets imdl (empty tank shape), vh and vi_n.
knobs = [0.001, 0.03, 1];
for k = 1:numel(knobs)
  imdl.hyperparameter.value = knobs(k);
  img_rec = inv_solve(imdl, vh, vi_n);
  figure; show_fem(img_rec);
  title(sprintf('Reconstruction, knob = %g', knobs(k)));
end

% Results (Dec 2 2026):
%   knob 0.001 -> fake patches from the noise
%   knob 0.03  -> soft blob in the right place (default, used for now)
%   knob 1     -> too blurry

% --- Report figure: true object and the three knob values side by side ----
fig = figure('Position', [100 100 1200 330]);
subplot(1, 4, 1); show_fem(img_i); axis off; title('True object');
for k = 1:numel(knobs)
  imdl.hyperparameter.value = knobs(k);
  img_rec = inv_solve(imdl, vh, vi_n);
  subplot(1, 4, k+1); show_fem(img_rec); axis off;
  title(sprintf('Knob = %g', knobs(k)));
end
here = fileparts(mfilename('fullpath'));
outfig = fullfile(here, '..', 'figures', 'sim1_knob_comparison.png');
print(fig, outfig, '-dpng', '-r150');
fprintf('Saved: %s\n', outfig);
