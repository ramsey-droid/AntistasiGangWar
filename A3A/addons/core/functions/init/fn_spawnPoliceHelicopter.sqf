/*
    Function: A3A_fnc_spawnPoliceHelicopter
    
    Description:
        Spawns police helicopter for maximum heat response.
        Only spawns if primal mode is disabled (gangs can have helicopters).
*/

#include "..\..\script_component.hpp"

// Police helicopters allowed - gangs can afford choppers

private _players = call A3A_fnc_playableUnits;
if (count _players == 0) exitWith {};

private _targetPlayer = selectRandom _players;
private _targetPos = getPosATL _targetPlayer;

// Check if rivals have helicopters
if (count (A3A_faction_riv get "vehiclesRivalsHelis") == 0) exitWith {
    Info("No police helicopters available in faction");
    [] spawn A3A_fnc_spawnPoliceSWAT; // Spawn SWAT instead
};

if (count A3A_policeStations == 0) exitWith { Info("No police stations available") };

private _station = [A3A_policeStations, _targetPos] call BIS_fnc_nearestPosition;
private _stationPos = getMarkerPos _station;

Info("Deploying police helicopter");

private _spawnPos = [_stationPos, 200, 400, 0, 0, 0.3, 0] call BIS_fnc_findSafePos;
_spawnPos set [2, 100]; // Spawn in air

// Helicopter crew
private _group = [_spawnPos, Rivals, (A3A_faction_riv get "groupsFireteam") select 0] call A3A_fnc_spawnGroup;

if (!isNull _group) then {
    private _heliType = selectRandom (A3A_faction_riv get "vehiclesRivalsHelis");
    private _vehicle = createVehicle [_heliType, _spawnPos, [], 0, "FLY"];
    
    // Crew the helicopter
    private _units = units _group;
    _units#0 assignAsDriver _vehicle;
    _units#0 moveInDriver _vehicle;
    
    if (count _units > 1) then {
        _units#1 assignAsGunner _vehicle;
        _units#1 moveInGunner _vehicle;
    };
    
    for "_i" from 2 to ((count _units) - 1) do {
        (_units#_i) assignAsCargoIndex [_vehicle, _i - 2];
        (_units#_i) moveInCargo _vehicle;
    };
    
    // Circle and search
    [_group, _targetPos, 500, 4, "MOVE", "AWARE"] call A3A_fnc_createWaypoint;
    [_group, _targetPos, 500, 4, "CYCLE"] call A3A_fnc_createWaypoint;
    
    // Cleanup
    [_group, _vehicle] spawn {
        params ["_group", "_vehicle"];
        sleep 1200; // 20 minutes
        {deleteVehicle _x} forEach (units _group);
        deleteVehicle _vehicle;
        deleteGroup _group;
    };
};

["TaskFailed", ["", "POLICE HELICOPTER IN THE AIR!"]] remoteExec ["BIS_fnc_showNotification", teamPlayer];
[petros, "alert", "Police chopper overhead! They're searching for us!"] remoteExec ["A3A_fnc_commsMP", 0];
