function monitorButtons
% Show raw button states using the current active-HIGH wiring.
% Run separately from mainControl. Stop with Ctrl+C.

    port = '/dev/cu.usbmodemACA70432EE782';
    pins = {'D5', 'D6', 'D7', 'D8', 'D11'};
    names = {'Left', 'Up', 'Fire', 'Down', 'Right'};
    pressedValue = 1; % Pressing connects the input to 5V.

    previousPauseState = pause('on');
    restorePause = onCleanup(@() pause(previousPauseState));
    a = arduino(port, 'UnoR4Wifi', 'Libraries', {});
    for index = 1:numel(pins)
        configurePin(a, pins{index}, 'DigitalInput');
    end

    disp('Raw button monitor: HIGH = PRESSED, LOW = released. Stop with Ctrl+C.');
    disp('No debounce or arming logic is applied.');
    while true
        states = cell(1, numel(pins));
        for index = 1:numel(pins)
            if readDigitalPin(a, pins{index}) == pressedValue
                states{index} = 'PRESSED';
            else
                states{index} = 'released';
            end
        end
        for index = 1:numel(pins)
            fprintf('%s (%s): %-8s  ', names{index}, pins{index}, states{index});
        end
        fprintf('\n');
        pause(0.1);
    end
end
