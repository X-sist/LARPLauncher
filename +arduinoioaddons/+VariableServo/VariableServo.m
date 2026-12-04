classdef VariableServo < matlabshared.addon.LibraryBase
    % Two independent servos using VarSpeedServoRA4M1 on the Uno R4.
    properties (Access = protected, Constant)
        LibraryName = 'VariableServo/VariableServo'
        DependentLibraries = {}
        LibraryHeaderFiles = {'VarSpeedServoRA4M1/VarSpeedServoRA4M1.h'}
        CppHeaderFile = fullfile(arduinoio.FilePath(mfilename('fullpath')), 'src', 'VariableServo.h')
        CppClassName = 'VariableServo'
    end
    properties (Access = private)
        Pin
        ServoID = []
        OwnsResource = false
    end
    methods
        function obj = VariableServo(parent, pin, initialPosition)
            if nargin < 3
                initialPosition = 0.35;
            end
            validateattributes(initialPosition, {'numeric'}, {'real', 'finite', 'scalar', '>=', 0, '<=', 1});
            obj.Parent = parent;
            obj.Pin = char(pin);
            if getResourceCount(parent, 'VariableServo') >= 2
                error('VariableServo:Capacity', 'This add-on supports two servos at a time.');
            end
            terminal = getTerminalsFromPins(parent, obj.Pin);
            if ~isempty(getResourceOwner(parent, terminal))
                error('VariableServo:PinInUse', 'Pin %s is already in use.', obj.Pin);
            end
            configurePinResource(parent, obj.Pin, 'VariableServo', 'DigitalOutput');
            incrementResourceCount(parent, 'VariableServo');
            obj.OwnsResource = true;
            % The firmware allocates a free slot; detaching one servo must
            % not change the ID of the other one. Pulse range: 700-2300 us.
            response = sendCommand(obj, obj.LibraryName, 1, ...
                uint8([terminal, round(initialPosition * 180)]));
            if numel(response) ~= 2 || response(1) ~= 1
                error('VariableServo:AttachFailed', 'The servo library could not attach to %s.', obj.Pin);
            end
            obj.ServoID = response(2);
        end
        function writePosition(obj, position, speed)
            if nargin < 3
                speed = 0; % Preserve the standard two-argument call behavior.
            end
            validateattributes(position, {'numeric'}, {'real', 'finite', 'scalar', '>=', 0, '<=', 1});
            validateattributes(speed, {'numeric'}, {'real', 'finite', 'scalar', 'integer', '>=', 0, '<=', 255});
            % Library speed: 1=slowest, 255=fastest, 0=unrestricted.
            obj.requireAttached();
            sendCommand(obj, obj.LibraryName, 2, uint8([obj.ServoID, round(position * 180), speed]));
        end
        function [position, moving] = readStatus(obj)
            obj.requireAttached();
            response = sendCommand(obj, obj.LibraryName, 3, uint8(obj.ServoID));
            if numel(response) ~= 2
                error('VariableServo:BadResponse', 'Unexpected response from servo firmware.');
            end
            position = double(response(1)) / 180;
            moving = logical(response(2));
        end
        function position = readPosition(obj)
            [position, ~] = obj.readStatus();
        end
        function waitForMotion(obj, timeout)
            if nargin < 2
                timeout = 30;
            end
            validateattributes(timeout, {'numeric'}, {'real', 'finite', 'scalar', 'positive'});
            stopOnExit = onCleanup(@() obj.stop());
            clock = tic;
            [~, moving] = obj.readStatus();
            while moving
                if toc(clock) > timeout
                    error('VariableServo:Timeout', ...
                        'Servo on %s did not complete its commanded trajectory within %.1f seconds.', obj.Pin, timeout);
                end
                pause(0.05);
                [~, moving] = obj.readStatus();
            end
        end
        function stop(obj)
            obj.requireAttached();
            sendCommand(obj, obj.LibraryName, 4, uint8(obj.ServoID));
        end
        function detach(obj)
            if obj.OwnsResource
                if ~isempty(obj.ServoID)
                    sendCommand(obj, obj.LibraryName, 5, uint8(obj.ServoID));
                end
                configurePinResource(obj.Parent, obj.Pin, 'VariableServo', 'Unset');
                decrementResourceCount(obj.Parent, 'VariableServo');
                obj.OwnsResource = false;
                obj.ServoID = [];
            end
        end
    end
    methods (Access = private)
        function requireAttached(obj)
            if ~obj.OwnsResource || isempty(obj.ServoID)
                error('VariableServo:Detached', 'The servo on %s is detached.', obj.Pin);
            end
        end
    end
    methods (Access = protected)
        function delete(obj)
            try
                obj.detach();
            catch
                % The Arduino connection may already have been closed.
            end
        end
    end
end
