% Quick test: how much does one bad electrode contact change the 40 readings?
% No coin, no noise, no image. Just the voltages.
% Nahom Zeray - EIT thesis

run('C:/Users/User/Desktop/EIT(official)/eidors-v3.12-ng/eidors/startup.m');

imdl = mk_common_model('c2c2', 8);
fmdl = imdl.fwd_model;

z0 = fmdl.electrode(1).z_contact;
fprintf('\nNormal contact value of every electrode: %g\n\n', z0);

% All electrodes good, tank all water
v_good = fwd_solve(mk_image(fmdl, 1));

% Make electrode 1 worse, step by step, and compare the readings
factors = [10 100 1000 1e6];
for f = factors
  fbad = fmdl;
  fbad.electrode(1).z_contact = z0 * f;
  v_bad = fwd_solve(mk_image(fbad, 1));
  change = abs(v_bad.meas - v_good.meas);
  fprintf('Electrode 1 contact x%-8g biggest change %.5f   readings changed by more than 0.001: %2d of 40\n', ...
          f, max(change), sum(change > 0.001));
end

% For comparison: how much does the plastic coin change the readings?
sel = @(x,y,z) (x-0.5).^2 + (y-0.3).^2 < 0.15^2;
img_coin = mk_image(fmdl, 1);
img_coin.elem_data = 1 - 0.99*elem_select(fmdl, sel);
v_coin = fwd_solve(img_coin);
fprintf('\nFor comparison, the coin changes the readings by up to %.5f\n', ...
        max(abs(v_coin.meas - v_good.meas)));
fprintf('And the noise we add is about %.3f\n', 0.02);
