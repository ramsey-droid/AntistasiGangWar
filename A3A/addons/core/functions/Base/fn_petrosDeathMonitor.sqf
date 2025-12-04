/*  Routine to handle Boss death for gang warfare - triggers game over

Environment: Server, spawned

Arguments: None

*/

#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

Info("Boss death monitor started");

while {alive petros} do {
    sleep 5;
};

Info("Boss has died - triggering game over");

// Wait a moment for death to register
sleep 2;

// Trigger loss condition check
[] call A3A_fnc_checkLossCondition;
