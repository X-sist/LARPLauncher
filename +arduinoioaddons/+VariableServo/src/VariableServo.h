#pragma once
#include "LibraryBase.h"
#include "VarSpeedServoRA4M1.h"

class VariableServo : public LibraryBase
{
public:
    VariableServo(MWArduinoClass& arduino)
    {
        libName = "VariableServo/VariableServo";
        arduino.registerLibrary(this);
    }

    void commandHandler(byte command, byte* data, unsigned int length) override
    {
        if (command == 1 && length == 2 && data[1] <= 180) {
            byte response[] = {0, 255};
            for (byte id = 0; id < MaxServos; ++id) {
                if (!servos[id].attached()) {
                    if (servos[id].attach(data[0], 700, 2300) != 0) {
                        servos[id].write(data[1]);
                        response[0] = 1;
                        response[1] = id;
                    } else if (servos[id].attached()) {
                        servos[id].detach();
                    }
                    break;
                }
            }
            sendResponseMsg(command, response, sizeof(response));
            return;
        }
        if (length >= 1 && data[0] < MaxServos && servos[data[0]].attached()) {
            VarSpeedServoRA4M1& servo = servos[data[0]];
            if (command == 2 && length == 3 && data[1] <= 180) {
                servo.write(data[1], data[2], false);
            } else if (command == 3 && length == 1) {
                byte response[] = {byte(servo.read()), byte(servo.isMoving())};
                sendResponseMsg(command, response, sizeof(response));
                return;
            } else if (command == 4 && length == 1) {
                servo.stop();
            } else if (command == 5 && length == 1) {
                servo.detach();
            }
        }
        sendResponseMsg(command, 0, 0);
    }

private:
    static constexpr byte MaxServos = 2;
    VarSpeedServoRA4M1 servos[MaxServos];
};
