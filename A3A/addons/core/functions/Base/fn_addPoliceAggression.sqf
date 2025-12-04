/*
Gang Warfare: Add Police Aggression
    Adds police aggression based on criminal activity. Similar to faction aggression but specifically tracks
    law enforcement heat level. High police aggression increases response chance and force levels.

Arguments:
    <SIDE> Police faction side (should be A3A_faction_riv)
    <NUMBER> The amount of aggression to add
    <NUMBER> The amount of minutes the aggression should stay

Return Value:
    <NIL>

Scope: Server
Environment: Any
Public: Yes

Example:
    [A3A_faction_riv, 15, 30] call A3A_fnc_addPoliceAggression;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params
[
    ["_side", A3A_faction_riv, [sideUnknown]],
    ["_aggroChange", 0, [0]],
    ["_aggroTime", 0, [0]]
];

_fn_convertMinutesToDecayRate =
{
    params ["_points", "_minutes"];
    if(_minutes == 0) then
    {
        Error("Minute parameter is 0, assuming 1");
        _minutes = 1;
    };
    (-1) * (_points / _minutes);
};

if(_aggroChange == 0) exitWith {};

//Wait until all other aggro change operations are done
waitUntil {!prestigeIsChanging};
prestigeIsChanging = true;

// Don't scale police aggression by player count - it's based on crimes committed
private _decayRate = [_aggroChange, _aggroTime] call _fn_convertMinutesToDecayRate;

aggressionStackPolice pushBack [_aggroChange, _decayRate];

[] call A3A_fnc_calculatePoliceAggression;
prestigeIsChanging = false;
