

# Self-Diagonising-IMU

**Author:** Manzi Alain Kevin, Aerospace Engineering, Kent State University

**Date:** December 2026


Drone IMU vibration detection and rejection in MATLAB and Simulink, using notch filters that track changing motor speed. 

MathWorks Global Student Challenge project 2026

An IMU is how a drone senses its own movement. Motor vibration confuses it, and my system cleans up the signal

# Self-Diagnosing IMU: Drone vibration rejection

Entry in progress for the MathWorks Global Student Challenge.

Project: Vibration Detection and Rejection from IMU Data.

## Files

- `imu_vibration_starter.m`: detects two vibration frequencies and removes them with fixed notch filters (MATLAB and Simulink).
- `imu_tracking.m`: notch filters that follow a changing motor frequency (MATLAB).
- `imu_simulink.m`: the same tracking method inside a Simulink model.

## How to run

Open a script in MATLAB and press Run. Simulink is needed for the Simulink parts.

## My Results (simulated gyro data, RMS error in rad/s)

| Test | Unfiltered | Comparison | This method |
|---|---|---|---|
| Constant motor speed | 0.2293 | low-pass 0.0245 | fixed notch 0.0195 |
| Speed ramp 85 to 120 Hz | 0.2294 | fixed notch 0.1870 | tracking notch 0.0330 |

## Limitations during the project.

Data is simulated. The second vibration is assumed to be at twice the main frequency. The estimate lags while motor speed changes.

## Use of generative AI

Claude (Anthropic) and Gemini suggested the better approach to use and helped me to understand the code better. I ran the code in MATLAB as well and checked for the best  results for my project, and this helped me to understand the concept better.

## My next move

Detect a damaged propeller from its vibration and raise a warning.
                                                                                              
                                                                                                By  MANZI ALAIN KEVIN
