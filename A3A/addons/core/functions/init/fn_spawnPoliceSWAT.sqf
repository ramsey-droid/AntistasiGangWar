/*
    Function: A3A_fnc_spawnPoliceSWAT
    
    Description:
        Spawns SWAT team response for high heat levels.
*/

#include "..\..\script_component.hpp"

private _players = call A3A_fnc_playableUnits;
if (count _players == 0) exitWith {};

private _targetPlayer = selectRandom _players;
private _targetPos = getPosATL _targetPlayer;

if (count A3A_policeStations == 0) exitWith { Info("No police stations available") };

private _station = [A3A_policeStations, _targetPos] call BIS_fnc_nearestPosition;
private _stationPos = getMarkerPos _station;

Info("Deploying SWAT team");

// SWAT uses better units and APCs
private _spawnPos = [_stationPos, 50, 150, 3, 0, 0.3, 0] call BIS_fnc_findSafePos;

// Main SWAT team
private _group = [_spawnPos, Rivals, (A3A_faction_riv get "groupsSquad") select 0] call A3A_fnc_spawnGroup;

if (!isNull _group) then {
    // Give them APCs if available
    private _vehType = if (count (A3A_faction_riv get "vehiclesRivalsAPCs") > 0) then {
        selectRandom (A3A_faction_riv get "vehiclesRivalsAPCs")
    } else {
        selectRandom (A3A_faction_riv get "vehiclesRivalsLightArmed")
    };
    
    private _vehicle = [_vehType, _spawnPos, 0] call A3A_fnc_spawnVehicle;
    
    {
        _x assignAsCargoIndex [_vehicle, _forEachIndex];
        _x moveInAny _vehicle;
    } forEach (units _group);
    
    // Aggressive hunt
    [leader _group, _targetPos, 1000] spawn A3A_fnc_attackDrillAI;
    
    // Cleanup
    [_group, _vehicle] spawn {
        params ["_group", "_vehicle"];
        sleep 1800; // 30 minutes
        {deleteVehicle _x} forEach (units _group);
        deleteVehicle _vehicle;
        deleteGroup _group;
    };
};

["TaskFailed", ["", "SWAT TEAM DEPLOYED! Take cover!"]] remoteExec ["BIS_fnc_showNotification", teamPlayer];
[petros, "alert", "SWAT team is hunting us! Get to cover!"] remoteExec ["A3A_fnc_commsMP", 0];
