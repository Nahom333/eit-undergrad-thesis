# Low-Cost Eight-Electrode EIT System (with faulty-electrode tests)

Undergraduate thesis, School of Electrical and Computer Engineering, Addis Ababa University (electronics stream).
Author: Nahom Zeray. Supervisor: Dr Lebsework Negash. Co-advisor: Dr Mengesha Mamo.

## What this project is
Electrical impedance tomography (EIT) creates a picture of what is inside an object by passing small currents between electrodes around it and measuring the voltages that occur. I am building a low-cost 8-electrode EIT system and testing it on a saline tank- how accurately it finds objects, and what happens to the image when one electrode makes bad contact or disconnects.

## Status
Dec 2026- design note 00 (how EIT works) and the first EIDORS simulation are done. Next- position-error and faulty-electrode simulations, then circuit simulations in LTspice.

## What is in this repo
| Folder | What goes there |
|---|---|
| docs/ | proposal, weekly logbook, report chapters, decision log |
| hardware/ | design notes per block, schematics, PCB files, bill of materials |
| firmware/ | STM32 code and the serial data format |
| host/ | laptop script that reads the STM32 and does the demodulation |
| eidors/ | Octave scripts that turn readings into images |
| analysis/ | scripts that compute SNR, position error, size error, fault results |
| tests/ | the written protocol for each experiment |
| data/ | raw and processed measurements |
| figures/ | plots and photos used in the report |

## Where to start
Read docs/00_START_HERE.md.

## Results
Coming as the experiments are done: noise level, position error, size error, faulty-electrode results and final cost.
