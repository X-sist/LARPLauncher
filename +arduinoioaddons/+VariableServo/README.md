# MATLAB variable-speed servos

The game now uses this add-on for both the aiming servo (D13) and firing servo
(D12). `settings.autoAimServoSpeed = 45` in `runMainControl.m` controls automatic
aiming. `moveServo` waits for the commanded movement to finish, with a
30-second timeout, before the game proceeds. Manual aiming, firing, and servo
startup use speed 0 (unrestricted) by default.

Each servo has its own firmware ID and initial position. Both use the existing
700-2300 us pulse limits. `writePosition(s, position, speed)` sets a speed;
`writePosition(s, position)` defaults to 0. `readPosition(s)` and
`waitForMotion(s, timeout)` provide the compatibility and completion methods.

The game calls `ensureVarSpeedServoLibrary` to install the dependency
when missing. The standard MATLAB `Servo` library is replaced by this add-on
in the game firmware; the two servo implementations are not loaded together.

The first run downloads [VarSpeedServoRA4M1](https://github.com/KaledSouky/VarSpeedServoRA4M1)
into `fullfile(arduinoio.CLIRoot, 'user', 'libraries', 'VarSpeedServoRA4M1')`.

Speeds 1-255 go from slowest to fastest; 0 means unrestricted speed. They are
library settings, not degrees per second. Positions are converted to integer
degrees internally.

Movement commands are nonblocking on the Arduino. MATLAB polls completion
with a 30-second timeout. Completion reflects the library's
commanded trajectory; the servo does not supply physical position feedback.
