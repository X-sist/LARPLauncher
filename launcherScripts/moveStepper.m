function moveStepper(angle, stepper, stepsPerRevolution)
    % Fixed camera: aim at an absolute step position from the startup zero.
    if nargin < 3
        stepsPerRevolution = 2000;
    end
    validateattributes(angle, {'numeric'}, {'real', 'finite', 'scalar'});
    validateattributes(stepsPerRevolution, {'numeric'}, {'real', 'finite', 'scalar', 'positive'});

    target = round(-angle * stepsPerRevolution / 360);
    stepper.stoprun();
    stopStepper = onCleanup(@() stepper.stoprun());
    stepper.moveTo(target);
    stepper.startrunToPosition();
    pause(5); % Fixed time allowed for aiming, in seconds.
    % if stepper.distanceToGo() ~= 0
    %    error('moveStepper:Incomplete', 'Stepper has not reached its target after the five-second aiming wait.');
    % end
end
