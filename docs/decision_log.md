# Decision log


### 2026-12-08- Simulating the faulty electrode

- I tested by raising one electrode's contact resistance up to x1,000,000, but the readings did not change at all (biggest change was 0.00000). The reason  is that the software assumes a perfect voltmeter and a perfect current source, and readings at current-carrying electrodes are skipped.

- So in simulation 3 I decided to model two clear faults instead which are current loss on injection (100%, 90%, 70%, 50%) and a disconnected electrode.

- Issues such as signal shrink, extra noise, common-mode error,are left for hardware because their size depends on my real circuit.

### 2026-12-09: Inverse crime check

- I made the voltages and reconstructed the image on the same mesh (the same triangles) which can make results look better than they are (the "inverse crime"). I meant that in the software and the real world, I made  the triangle the same, but in real world, a coin can be can't be made of triangle only since it is circle, so I made the trangles much finer so that together It can simulate the real coin.

- I made the voltages on a finer mesh (d2c2) and kept the reconstruction on c2c2.

- When seeing the Result the mesh mismatch was 0.0013, about 15 times smaller than the
noise (0.02), so my results barely changed. 

- So I decided to keep the finer mesh for all "real world" voltages from now on.

Noise level

 - I add noise of 0.02 to every reading. The average empty-tank reading is
0.78, so the SNR is about 32 dB. Real low-cost systems reach 40-55 dB, so my results are a worst case.

### 2026-12-16: Tank size

- My tank will be about 20 cm across (radius 10 cm). It is easy to get and makes the maths simple: every simulation distance times 10 gives centimetres.

### 2026-12-16: Main circuit numbers

- Drive frequency: 10 kHz (fallback 5 kHz). Far above the 50 Hz hum, good electrode contact, easy for the op-amps and the ADC.
- Current: about 1 mA. Clear signal, and the current source can handle a path of up to about 10 kOhm before it runs out of voltage (5 mA would only handle about 2 kOhm). Also within the medical limit at 10 kHz (to verify). If the noise is too high, average more cycles instead of raising the current.
- Supply: ±12 V for the analog circuits, giving an output ceiling of about ±10 V. The STM32 runs on 3.3 V, so the signal needs a level shift before the ADC.
- The STM32 board must have a DAC (the Blue Pill STM32F103C8 does not).
