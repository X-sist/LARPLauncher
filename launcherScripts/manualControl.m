function manualControl(aimServo, firingServo, stepper, fireButton, settings)
    % Direction buttons aim; one Fire click shoots and ends the turn.
    stopStepper = onCleanup(@() stepper.stoprun());
    stopFireCapture = onCleanup(@() fireButton.enableCapture(false));
    stepper.setSpeed(0);
    stepper.startrunSpeed();
    fireButton.enableCapture(true);
    disp('[Player] Hold a direction to aim. Tap and release Fire to shoot.');
    reportedReady = false;

    while true
        [shot, ~, ready, buttons] = fireButton.takePresses();
        if shot > 0
            fireButton.enableCapture(false);
            stepper.stoprun();
            fireBall(firingServo, settings);
            return;
        end
        if ready && ~reportedReady
            disp('[Player] READY: tap and release Fire to shoot.');
            reportedReady = true;
        end

        % Buttons arrive in left, up, down, right order.
        pressed = double(buttons == settings.pressedValue);
        stepper.setSpeed((pressed(4) - pressed(1)) * settings.stepperSpeed);
        vertical = pressed(2) - pressed(3);
        if vertical ~= 0
            position = readPosition(aimServo) + vertical * settings.aimStep;
            position = max(settings.movementLimits(1), min(settings.movementLimits(2), position));
            writePosition(aimServo, position);
            pause(settings.aimPause);
        end
        pause(settings.loopPause);
    end
end
