 # How EIT Works (Design Note 00)
Nahom Zeray  

---

### 1. Current Flow in the Saline Tank

Current enters at Electrode 1 and exits at Electrode 2. Because the saline solution is a continuous conductor, current does not flow in a straight line. Instead, it spreads out through the water. For the adjacent electrodes, most of the current stays near the tank wall between 1 and 2, while only a small portion reaches the center and the opposite boundary.

---

### 2. Effect of a Non-Conductive Object

Because plastic does not conduct electricity, current cannot pass through it. The current lines spread over all available paths and squeeze around the outer surface of the object. This alters the electric field inside the tank, which produces measurable voltage changes at the sensing electrodes on the boundary, especially those closest to the object.

---

### 3. Need for Multiple Injection Pairs

A single injection pair only shows the tank from one direction, providing good sensitivity near that pair but very little information elsewhere. Rotating the injection through all 8 adjacent pairs around the tank shows the interior from multiple angles. This provides more independent data to estimate the location and size of internal objects.

---

### 4. Throwing Away Current-Carrying Electrodes

At the two electrodes carrying current, the injection current creates a large, unpredictable voltage drop between the metal and the water due to contact impedance. This contact drop is much larger than the actual signal from the water, so we discard any reading that touches a current-carrying electrode.

The high-impedance buffers work on the quiet electrodes being sensed so almost zero current flows into the buffer, so there is no significant drop on the sensing side. The same eight electrodes take turns: an electrode that carries current in one step becomes a quiet sensing electrode in another step.

---

### 5. Forward vs. Inverse Problem and Noise

* The **Forward Problem** is easy: For example, If there is a black box with 2 resistors inside it connected in series, and we know the resistance values to be 3 ohm and 7 ohm, the meter will read 10 ohm. So in EIT if what is inside the tank is known, the 40 voltages values at the electrodes can be calculated.

* The **Inverse Problem** is hard: If the meter reads 10 ohm, there are many possibilities of the individual resistance combination. the resistance values could be 3 and 7 or 5 and 5. so EIT is the same, many insides fit my 40 readings, so the image is a best guess. Noise also makes the inverse problem harder, and since the op-amps add a little noise to every voltage, even more insides fit.

**Smoothing (regularization)**

Many different insides fit my 40 readings, so the software needs a rule to pick one picture. The rule is: prefer a smooth picture, where neighbouring triangles are alike. This makes sense because real objects are solid lumps, not scattered dots.

Without this rule, noise causes a problem. Each reading has a small random error from the op-amps. The software thinks that error comes from something inside the tank, so it draws fake spots that are not there. The smoothing rule stops this.

There are two goals pulling against each other: fit the readings, and keep the picture smooth. A knob called the hyperparameter sets the balance:
- Low knob: the picture follows the noise and shows fake spots.
- High knob: the picture is very blurry, and a small object can disappear.
- Middle: a soft blob near the real position.

The price of smoothing is blur, because it also softens the real edges of the object. Noisy circuits need a higher knob, so the image gets blurrier. Quiet circuits allow a lower knob and a sharper image. This is why low-noise hardware matters in my design.

---

### 6. Why EIT Images Are Blurry

The blur comes from two sources:
1. Electrical current diffuses and spreads out smoothly through conductive water rather than traveling in straight lines like an X-ray beam, losing fine edge details.
2. Because the inverse problem is sensitive to noise, reconstruction software deliberately applies smoothing to prevent noise from turning into fake conductivity color artifacts. 

Blur and noise trade against each other, which is why keeping analog hardware noise low is critical to image quality.