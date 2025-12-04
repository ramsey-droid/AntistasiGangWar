/*
    Function: A3A_fnc_spawnPolicePatrol
    
    Description:
        Spawns a basic police patrol near player activity.
        Uses rivals faction as police.
*/

#include "..\..\script_component.hpp"

private _players = call A3A_fnc_playableUnits;
if (count _players == 0) exitWith {};

private _targetPlayer = selectRandom _players;
private _targetPos = getPosATL _targetPlayer;

// Find nearby road
private _roads = _targetPos nearRoads 500;
if (count _roads == 0) exitWith { Info("No roads found for police patrol") };

private _road = selectRandom _roads;
private _spawnPos = getPosATL _road;

Info_1("Spawning police patrol near %1", _spawnPos);

// Use rivals faction (police)
private _group = [_spawnPos, Rivals, (A3A_faction_riv get "groupsSentry") select 0] call A3A_fnc_spawnGroup;

if (isNull _group) exitWith { Error("Failed to spawn police patrol") };

// Give them a patrol car
private _vehType = selectRandom (A3A_faction_riv get "vehiclesRivalsCars");
private _vehicle = [_vehType, _spawnPos, 0] call A3A_fnc_spawnVehicle;

{
    _x assignAsCargoIndex [_vehicle, _forEachIndex];
    _x moveInCargo _vehicle;
} forEach (units _group);

// Patrol behavior
[_group, _targetPos, 400] spawn A3A_fnc_patrolLoop;

// Cleanup after 15 minutes
[_group, _vehicle] spawn {
    params ["_group", "_vehicle"];
    sleep 900;
    {deleteVehicle _x} forEach (units _group);
    deleteVehicle _vehicle;
    deleteGroup _group;
};

["TaskFailed", ["", "Police patrol spotted in the area!"]] remoteExec ["BIS_fnc_showNotification", teamPlayer];
