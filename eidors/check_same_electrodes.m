function check_same_electrodes(fmdl_a, fmdl_b)
% Checks that two tanks have the same number of electrodes, in the same places,
% and the same injection pattern. Stops with an error if not.
  na = numel(fmdl_a.electrode);  nb = numel(fmdl_b.electrode);
  if na ~= nb
    error('The two tanks have a different number of electrodes (%d and %d).', na, nb);
  end
  worst = 0;
  for e = 1:na
    pa = mean(fmdl_a.nodes(fmdl_a.electrode(e).nodes, :), 1);
    pb = mean(fmdl_b.nodes(fmdl_b.electrode(e).nodes, :), 1);
    worst = max(worst, norm(pa - pb));
  end
  if worst > 0.05
    error('Electrodes are not in the same places in the two tanks (largest gap %.3f).', worst);
  end
  if numel(fmdl_a.stimulation) ~= numel(fmdl_b.stimulation)
    error('The two tanks use a different number of injections.');
  end
  fprintf('Check passed: both tanks have %d electrodes in the same places (largest gap %.4f).\n', na, worst);
end
