

# <ins>Self-Diagnosing IMU: Drone Vibration Rejection</ins>

**Author:** Manzi Alain Kevin, Aerospace Engineering, Kent State University  
**Date:** December 2026  

![MathWorks Global Student Challenge project 2026](https://img.shields.io/badge/MathWorks_Global_Student_Challenge_project_2026-blue)

Drone IMU vibration detection and rejection in MATLAB and Simulink, using notch filters that track changing motor speed. Entry in progress for the **MathWorks Global Student Challenge** (*Vibration Detection and Rejection from IMU Data*).

## What is an IMU?
An IMU is how a drone senses its own movement. Motor vibration confuses the readings, and this system detects and cleans up the signal.

## <ins>Files</ins>
- `imu_tracking.m` — Notch filters that follow a changing motor frequency (MATLAB).
- `imu_tracking3.m` — Updated tracking script.
- `imu_simulink.m` — Tracking method paired with the Simulink model.
- `simulation.m` — Simulation script for testing IMU data.

## <ins>How to Run</ins>
Open any `.m` script in MATLAB and press **Run**. Simulink is required to run the Simulink portions of this project.

## Results (Simulated Gyro Data, RMS Error in rad/s)

| Test | Unfiltered | Comparison | This Method |
|---|---|---|---|
| Constant motor speed | 0.2293 | Low-pass: 0.0245 | Fixed notch: 0.0195 |
| Speed ramp (85 to 120 Hz) | 0.2294 | Fixed notch: 0.1870 | Tracking notch: 0.0330 |

## Screenshots

### 1. Constant Motor Speed Test
![Constant motor speed filtering results](Screenshot%202026-12-22%20201335.png)
*Comparison of the unfiltered gyro signal, low-pass filter, and fixed notch filter at constant motor speed (replace this line if this screenshot shows a different test).*

### 2. Speed Ramp Test (85 to 120 Hz)
![Speed ramp tracking notch results](Screenshot%202026-12-22%20202021.png)
*Tracking notch filter following a changing motor frequency from 85 to 120 Hz compared against a fixed notch filter.*

### 3. Simulink Model Overview
![Simulink block diagram](Screenshot%202026-12-25%20023943.png)
*Simulink block diagram showing how the IMU signal is processed and filtered in real time.*

### 4. Simulation Output / Frequency Spectrum
![Simulation output plot](Screenshot%202026-12-25%20024019.png)
*Time-domain or frequency-domain output confirming the vibration peaks are reduced after filtering.*



### 6. Additional Model / Plot View
![Additional model or plot view](Screenshot%202026-12-25%20041308.png)
*Supplemental plot or Simulink view from the project testing.*


## <ins>Limitations</ins>
- Data is simulated rather than recorded from flight hardware.
- The second vibration harmonic is assumed to be at twice the main frequency.
- The frequency estimate lags slightly while motor speed changes rapidly.

## Use of Generative AI
Gemini suggested the tracking approach and helped explain the concepts. All code was run, tested, and verified in MATLAB to evaluate the results.

## Next Steps
Detect a damaged propeller from its vibration signature and raise a warning.


                                                               @ By MANZI Alain Kevin
