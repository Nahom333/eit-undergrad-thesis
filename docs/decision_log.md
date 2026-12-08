# Decision log


### 2026-12-08- Simulating the faulty electrode

- I tested by raising one electrode's contact resistance up to x1,000,000, but the readings did not change at all (biggest change was 0.00000). The reason  is that the software assumes a perfect voltmeter and a perfect current source, and readings at current-carrying electrodes are skipped.

- So in simulation 3 I decided to model two clear faults instead which are current loss on injection (100%, 90%, 70%, 50%) and a disconnected electrode.

- Issues such as Signal shrink, extra noise, common-mode error,are left for hardware because their size depends on my real circuit.