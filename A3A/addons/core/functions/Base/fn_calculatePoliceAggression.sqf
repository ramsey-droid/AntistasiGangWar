/*
Gang Warfare: Calculate Police Aggression
    Calculates current police aggression level based on the aggression stack.
    Determines police response chance and force levels.

Return Value:
    <NIL>

Scope: Server
Environment: Any
Public: No

Example:
    [] call A3A_fnc_calculatePoliceAggression;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Decay is handled in aggressionUpdateLoop, just calculate total
private _newValue = 0;
{ _newValue = _newValue + (_x select 0) } forEach aggressionStackPolice;
aggressionPolice = _newValue;

// Calculate aggression level (1-5, similar to faction aggression)
// Bounds check with 2.5 point buffer to prevent flickering
private _levelBounds = [((aggressionLevelPolice - 1) * 20) - 2.5, aggressionLevelPolice * 20 + 2.5];

// Update level if outside bounds
if !(_newValue >= (_levelBounds select 0) && {_newValue <= (_levelBounds select 1)}) then
{
    private _oldLevel = aggressionLevelPolice;
    aggressionLevelPolice = ((ceil (_newValue / 20)) min 5) max 1;
    publicVariable "aggressionLevelPolice";
    
    // Notify players of police heat level changes
    if (aggressionLevelPolice > _oldLevel) then {
        ["Police Heat Increased", format ["Police heat level increased to %1", [aggressionLevelPolice] call A3A_fnc_getAggroLevelString]] remoteExec ["A3A_fnc_customHint", teamPlayer];
    } else {
        ["Police Heat Decreased", format ["Police heat level decreased to %1", [aggressionLevelPolice] call A3A_fnc_getAggroLevelString]] remoteExec ["A3A_fnc_customHint", teamPlayer];
    };
};

publicVariable "aggressionPolice";
publicVariable "aggressionStackPolice";
