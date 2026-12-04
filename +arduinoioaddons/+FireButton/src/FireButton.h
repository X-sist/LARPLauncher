#pragma once

#include "LibraryBase.h"

class FireButton : public LibraryBase
{
public:
    FireButton(MWArduinoClass& arduino)
    {
        libName = "FireButton/FireButton";
        arduino.registerLibrary(this);
    }

    void loop() override
    {
        // Keep debounce history through motor movement and goal verification.
        // Disabled phases track levels but never record button events.
        if (configured) sample();
    }

    void commandHandler(byte command, byte* data, unsigned int length) override
    {
        if (command == Configure && (length == 2 || length == 6)) {
            pin = data[0];
            pressedLevel = data[1];
            hasDirections = length == 6;
            if (hasDirections) {
                for (byte i = 0; i < 4; ++i) directionPins[i] = data[i + 2];
            }
            rawPressed = digitalRead(pin) == pressedLevel;
            stablePressed = rawPressed;
            rawChangedAt = micros();
            configured = true;
            state = Disabled;
            pressCount = 0;
        } else if (command == SetEnabled && length == 1 && configured) {
            state = data[0] ? WaitingForRelease : Disabled;
            pressCount = 0;
            // Already released inputs can be ready immediately. A held button
            // still has to be released before a new click can start.
            sample();
        } else if (command == ReadPresses && length == 0 && configured) {
            byte level = sample();
            byte response[7] = {pressCount, level, byte(state == WaitingForPress), 0, 0, 0, 0};
            if (hasDirections) {
                for (byte i = 0; i < 4; ++i) response[i + 3] = digitalRead(directionPins[i]);
            }
            pressCount = 0;
            sendResponseMsg(command, response, hasDirections ? 7 : 3);
            return;
        }
        sendResponseMsg(command, 0, 0);
    }

private:
    enum Command : byte { Configure = 1, SetEnabled = 2, ReadPresses = 3 };
    enum State : byte { Disabled, WaitingForRelease, WaitingForPress, WaitingForClickRelease, Complete };
    static constexpr unsigned long ReleaseDebounceMicros = 15000;
    static constexpr unsigned long PressDebounceMicros = 35000;

    byte pin = 0;
    byte pressedLevel = HIGH;
    byte pressCount = 0;
    byte directionPins[4] = {};
    State state = Disabled;
    bool configured = false;
    bool hasDirections = false;
    bool rawPressed = false;
    bool stablePressed = false;
    unsigned long rawChangedAt = 0;

    byte sample()
    {
        byte level = digitalRead(pin);
        bool pressed = level == pressedLevel;
        unsigned long now = micros();
        if (pressed != rawPressed) {
            rawPressed = pressed;
            rawChangedAt = now;
        }

        unsigned long debounce = rawPressed ? PressDebounceMicros : ReleaseDebounceMicros;
        if (rawPressed != stablePressed && now - rawChangedAt >= debounce) {
            stablePressed = rawPressed;
            if (stablePressed && state == WaitingForPress) {
                state = WaitingForClickRelease;
            } else if (!stablePressed && state == WaitingForClickRelease) {
                // Confirm a full click, once per phase, on stable release.
                pressCount = 1;
                state = Complete;
            }
        }
        if (state == WaitingForRelease && !rawPressed && !stablePressed &&
                now - rawChangedAt >= ReleaseDebounceMicros) {
            state = WaitingForPress;
        }
        return level;
    }
};
