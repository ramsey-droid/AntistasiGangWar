/*
    Function: A3A_fnc_applyGangSettings
    
    Description:
        Applies gang settings server-side
    
    Parameters:
        _gangData: HashMap - Gang configuration data
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

if (!isServer) exitWith {};

params ["_gangData"];

// Store gang data globally
A3A_gangData = _gangData;
publicVariable "A3A_gangData";

private _gangName = _gangData get "name";
private _origin = _gangData get "origin";
private _originData = A3A_gangOrigins get _origin;

// Apply starting resources
if (!isNil "_originData") then {
    private _startMoney = _originData get "startingMoney";
    private _startHR = _originData get "startingHR";
    
    // Set initial resources
    server setVariable ["resourcesFIA", _startMoney, true];
    server setVariable ["hr", _startHR, true];
    
    Info_3("Applied gang settings: %1, Money: %2, HR: %3", _gangName, _startMoney, _startHR);
};

// Apply gang template to rebel faction
[] call A3A_fnc_applyGangTemplate;

// Broadcast to all clients
["GangCreated", [_gangName, _origin]] remoteExecCall ["BIS_fnc_showNotification", 0];
