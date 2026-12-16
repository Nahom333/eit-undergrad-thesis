# Open questions and design choices

This table records the design choices my proposal did not fix, with my answer and the reason for each.

| # | Question | My answer | Why / what I based it on | Date decided |
|---|---|---|---|---|
| 1 | Drive frequency (what Hz do I inject at?) | 10 kHz (fallback 5 kHz) | Far above the 50 Hz hum, good electrode contact (the contact acts like a capacitor), comfortable for the op-amps and STM32 ADC, common in low-cost EIT | 2026-12-16 |
| 2 | Current amplitude (peak, in mA or uA) | About 1 mA at 10 kHz | Leaves about 5-10x spare voltage for bad contacts (path about 1-2 kOhm, estimate to be measured), clear signal, within the medical limit of about 1 mA at 10 kHz (to verify in IEC 60601), common in EIT | 2026-12-16 |
| 3 | Supply rails for the analog part (single or dual?) | Dual ±12 V for the op-amps; STM32 on its own 3.3 V | AC signal swings above and below zero, so dual rails. ±12 V gives an output ceiling of about ±10 V, so at 1 mA the path can reach about 10 kOhm before the current source runs out. TL071/TL084/NE5532 all fine at ±12 V. A level shift to 0-3.3 V is needed before the ADC (later) | 2026-12-16 |
| 4 | The noise limit for the "Noise within the limit?" decision | | The flow chart branches on this. Write the number BEFORE you measure, or you will be tempted to pick it afterwards | |
| 5 | Tank diameter and water depth | 20 cm across (radius 10 cm). Depth still to decide. | Easy to get, easy maths (simulation distance x 10 = cm), similar to other student setups | 2026-12-16 |
| 6 | Electrode material and size | | Stainless steel is common. What will you have access to? | |
| 7 | Salt concentration / water conductivity | | Measure it with something, do not guess | |
| 8 | Plastic object sizes and the positions you will test | | Positions must be measurable with a ruler (specific objective 3) | |
| 9 | How many frames per test position, and at what frame rate | | More frames = better noise statistics | |
| 10 | Which fault levels to test (open circuit, and which stepped contact impedances) | | Specific objective 4 says "disconnect or degrade". Pick the resistor values in advance | |
| 11 | Hand-etched board or JLCPCB, and who decides | | Decision point at the end of week 5 | |
| 12 | Which GREIT metrics exactly (position error, resolution, shape deformation, ringing, amplitude response) | | Your proposal names position error. Decide whether to report the others | |

Reference to check: the reference list in the proposal still has incomplete entries (items 4, 5, 7, 8 lack authors/years or volume numbers). Fix before the final report.
