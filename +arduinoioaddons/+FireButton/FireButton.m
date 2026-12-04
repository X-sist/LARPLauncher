classdef FireButton < matlabshared.addon.LibraryBase
    % Capture one debounced click (press and release) per enabled phase.
    properties (Access = protected, Constant)
        LibraryName = 'FireButton/FireButton'
        DependentLibraries = {}
        LibraryHeaderFiles = {}
        CppHeaderFile = fullfile(arduinoio.FilePath(mfilename('fullpath')), 'src', 'FireButton.h')
        CppClassName = 'FireButton'
    end

    properties (Access = private)
        HasDirections = false
    end

    properties (Access = private, Constant)
        Configure = 1
        SetEnabled = 2
        ReadPresses = 3
    end

    methods
        function obj = FireButton(parent, pin, pressedValue, directionPins)
            % The caller configures the pin's input mode before creating the add-on.
            obj.Parent = parent;
            terminal = getTerminalsFromPins(parent, pin);
            terminals = [];
            if nargin >= 4 && ~isempty(directionPins)
                if numel(directionPins) ~= 4
                    error('FireButton:Directions', 'Provide four direction pins: left, up, down, right.');
                end
                terminals = cellfun(@(p) getTerminalsFromPins(parent, p), directionPins);
                obj.HasDirections = true;
            end
            sendCommand(obj, obj.LibraryName, obj.Configure, uint8([terminal, pressedValue, terminals]));
        end

        function enableCapture(obj, enabled)
            % Enabling starts a new phase; disabling discards pending input.
            sendCommand(obj, obj.LibraryName, obj.SetEnabled, uint8(enabled));
        end

        function [count, level, ready, directions] = takePresses(obj)
            response = sendCommand(obj, obj.LibraryName, obj.ReadPresses, uint8([]));
            expectedLength = 3 + 4 * obj.HasDirections;
            if numel(response) ~= expectedLength
                error('FireButton:FirmwareVersion', ...
                    'FireButton firmware is outdated. Restart mainControl to rebuild the Arduino server.');
            end
            count = double(response(1));
            level = double(response(2));
            ready = logical(response(3));
            directions = double(response(4:end));
        end
    end
end
