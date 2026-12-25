# Self-Diagonising-IMU

Drone IMU vibration detection and rejection in MATLAB and Simulink, using notch filters that track changing motor speed. MathWorks Global Student Challenge project 

An IMU is how a drone senses its own movement. Motor vibration confuses it, and my system cleans up the signal

# Self-Diagnosing IMU: drone vibration rejection

Entry in progress for the MathWorks Global Student Challenge.
Project: Vibration Detection and Rejection from IMU Data.

## Files

- `imu_vibration_starter.m`: detects two vibration frequencies and removes them with fixed notch filters (MATLAB and Simulink).
- `imu_tracking.m`: notch filters that follow a changing motor frequency (MATLAB).
- `imu_tracking_simulink.m`: the same tracking method inside a Simulink model.

## How to run

Open a script in MATLAB and press Run. Simulink is needed for the Simulink parts.

## Results (simulated gyro data, RMS error in rad/s)

| Test | Unfiltered | Comparison | This method |
|---|---|---|---|
| Constant motor speed | 0.2293 | low-pass 0.0245 | fixed notch 0.0195 |
| Speed ramp 85 to 120 Hz | 0.2294 | fixed notch 0.1870 | tracking notch 0.0330 |

## Limitations

Data is simulated. The second vibration is assumed to be at twice the main frequency. The estimate lags while motor speed changes.

## Use of generative AI

Claude (Anthropic) suggested the approach and wrote the initial scripts. I ran them in MATLAB and checked the results.

## Next step

Detect a damaged propeller from its vibration and raise a warning.
