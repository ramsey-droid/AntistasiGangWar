/*
    Function: A3A_fnc_raisePoliceHeat
    
    Description:
        Raises the police heat level based on gang activity.
        Call this when gang commits crimes/attacks.
    
    Parameters:
        _amount: Number - Heat to add (1-5 recommended)
        _reason: String (optional) - Reason for heat increase
    
    Example:
        [2, "Territory takeover"] call A3A_fnc_raisePoliceHeat;
*/

#include "..\..\script_component.hpp"

params ["_amount", ["_reason", ""]];

// Check if gang mode is enabled
private _gangMode = !(isNil "A3A_gangData") && {A3A_gangData getOrDefault ["enabled", false]};
if (!_gangMode) exitWith {};

if (areRivalsDefeated) exitWith {};

// Increase heat
private _oldHeat = A3A_policeHeatLevel;
A3A_policeHeatLevel = (A3A_policeHeatLevel + _amount) min 5;
publicVariable "A3A_policeHeatLevel";

// Reset decay timer
A3A_policeHeatDecayTime = time + 300;

// Notify if heat level changed
if (A3A_policeHeatLevel != _oldHeat) then {
    private _msg = format ["Police heat increased to level %1!", A3A_policeHeatLevel];
    if (_reason != "") then {
        _msg = format ["%1 Reason: %2", _msg, _reason];
    };
    
    private _warning = call {
        if (A3A_policeHeatLevel == 1) exitWith { "Police are investigating." };
        if (A3A_policeHeatLevel == 2) exitWith { "Police are actively searching for us!" };
        if (A3A_policeHeatLevel == 3) exitWith { "SWAT teams are being deployed!" };
        if (A3A_policeHeatLevel == 4) exitWith { "Police helicopters in the air! Lay low!" };
        if (A3A_policeHeatLevel >= 5) exitWith { "MAXIMUM HEAT! Police are coming in force!" };
        ""
    };
    
    [petros, "alert", _warning] remoteExec ["A3A_fnc_commsMP", 0];
};

Info_2("Police heat raised by %1 (now %2)", _amount, A3A_policeHeatLevel);
