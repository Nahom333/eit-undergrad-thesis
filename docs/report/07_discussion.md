# 7. Discussion, limits and future work

## Limitations of the simulations

**Simplified model.** My simulation is simpler than the real system. I simulate a flat 2D circle, but a real tank is 3D, so current also spreads up and down. In the simulation the electrodes are tiny points, but real electrodes have width and length, which affects how current is injected and voltage is sensed. Also, the simulated current source and voltmeter are perfect, while real ones are not.

**Smoothing knob.** I used a smoothing knob (hyperparameter) of 0.03 because it is the EIDORS default and it gave a good balance between fake spots and blur in simulation 1. I kept it fixed in all simulations so that the results can be compared fairly. I did not search for the best possible value.

**One coin in simulation 3.** In simulation 3, I only tested one coin position (halfway out) and one coin size, with the bad electrode near, in the middle and far from the coin. As future work, I can test a bigger coin and a coin in the centre of the tank, to see whether the results change.

**When the electrode fails.** In simulation 3, I assumed the electrode went bad after the empty-tank measurement, which happens in real life when an electrode comes loose during monitoring. If the electrode were already faulty in both measurements, part of the fault would probably cancel out, because the software compares the two. A fault that stays the same does little harm; the dangerous case is a fault that appears or changes between the two measurements, which is the case I simulated.

**Inverse crime (checked).** I first made the voltages and reconstructed the image on the same mesh, which can make results look better than they are. I checked this by making the voltages on a finer mesh. The mismatch was about 15 times smaller than the noise, so my results barely changed.

**Noise level.** The noise I add (0.02) gives an SNR of about 32 dB. Real low-cost EIT systems reach about 40 to 55 dB, so my results are a worst case.

## Units

All distances in my simulations are fractions of the tank radius. My tank is 20 cm across (radius 10 cm), so every distance times 10 gives centimetres. For example, the software found a 3 cm object with an average position error of about 5 mm.

## Future work

- Test a bigger coin and a coin in the centre in simulation 3.
- Test a fault that is present in both measurements.
- Repeat simulations 2 and 3 at a realistic noise level (about 55 dB).
- Measure signal shrink, extra noise and common-mode error on the real hardware.
- Automatic fault detection and compensation, human use, other applications.
