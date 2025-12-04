/*
    Function: A3A_fnc_spawnPoliceResponse
    
    Description:
        Spawns police response team with vehicles actively searching for gang members.
*/

#include "..\..\script_component.hpp"

private _players = call A3A_fnc_playableUnits;
if (count _players == 0) exitWith {};

// Find nearest police station
private _targetPlayer = selectRandom _players;
private _targetPos = getPosATL _targetPlayer;

if (count A3A_policeStations == 0) exitWith { Info("No police stations available") };

private _station = [A3A_policeStations, _targetPos] call BIS_fnc_nearestPosition;
private _stationPos = getMarkerPos _station;

Info_2("Police responding from %1 to gang activity near %2", _station, _targetPos);

// Spawn 2-3 patrol cars
private _vehCount = 2 + floor (random 2);

for "_i" from 1 to _vehCount do {
    private _spawnPos = [_stationPos, 50, 150, 3, 0, 0.3, 0] call BIS_fnc_findSafePos;
    
    private _group = [_spawnPos, Rivals, (A3A_faction_riv get "groupsFireteam") select 0] call A3A_fnc_spawnGroup;
    
    if (!isNull _group) then {
        private _vehType = selectRandom (A3A_faction_riv get "vehiclesRivalsLightArmed");
        private _vehicle = [_vehType, _spawnPos, 0] call A3A_fnc_spawnVehicle;
        
        {
            _x assignAsCargoIndex [_vehicle, _forEachIndex];
            _x moveInAny _vehicle;
        } forEach (units _group);
        
        // Hunt players
        [leader _group, _targetPos, 800] spawn A3A_fnc_attackDrillAI;
        
        // Cleanup
        [_group, _vehicle] spawn {
            params ["_group", "_vehicle"];
            sleep 1200; // 20 minutes
            {deleteVehicle _x} forEach (units _group);
            deleteVehicle _vehicle;
            deleteGroup _group;
        };
    };
    
    sleep 5;
};

["TaskFailed", ["", format ["Police units responding! %1 vehicles inbound!", _vehCount]]] remoteExec ["BIS_fnc_showNotification", teamPlayer];
