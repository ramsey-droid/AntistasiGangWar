if (!isServer) exitWith {};

/*  Checks if the marker should change its owner after a unit died and flips it if need be
    Execution on: Server
    Scope: Internal
    Params:
        _marker : STRING : Name of the marker the unit died on
        _side : SIDE : Side of the unit which died
    Returns:
        Nothing
*/
params ["_marker", "_side"];
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if ((isNil "_marker") or (isNil "_side")) exitWith {};

//Await lock
waitUntil {!zoneCheckInProgress};
zoneCheckInProgress = true;

//If marker is a different side than the unit which died on it, we don't care
if(_side != sidesX getVariable [_marker, sideUnknown]) exitWith
{
    zoneCheckInProgress = false
};

private _enemy1 = sideUnknown;
private _enemy2 = sideUnknown;

switch (_side) do
{
    case (teamPlayer):
    {
        _enemy1 = Invaders;
    	_enemy2 = Occupants;
    };
    case (Occupants):
    {
        _enemy1 = Invaders;
		_enemy2 = teamPlayer;
    };
    case (Invaders):
    {
        _enemy1 = Occupants;
        _enemy2 = teamPlayer;
    };
};

[0,0,0] params ["_defenderUnitCount", "_enemy1UnitCount", "_enemy2UnitCount"];

// Use average marker size to force reasonable behaviour with highly rectangular targets
private _capRadius = ((markerSize _marker select 0) + (markerSize _marker select 1)) / 2;
_capRadius = _capRadius max 50;

private _markerPos = getMarkerPos _marker;
private _units = allUnits inAreaArray [_markerPos, _capRadius, _capRadius];
{
    if !(_x call A3A_fnc_canFight) then { continue };
    if (vehicle _x isKindOf "Air") then { continue };
    private _value = linearConversion [_capRadius/2, _capRadius, _markerPos distance2d _x, 1, 0, true];
    switch (side _x) do				// Not side group because we don't count undercover
    {
        case (_side): {_defenderUnitCount = _defenderUnitCount + _value};
        case (_enemy1): {_enemy1UnitCount = _enemy1UnitCount + _value};
        case (_enemy2): {_enemy2UnitCount = _enemy2UnitCount + _value};
    };
} forEach _units;

Debug_7("ZoneCheck at %1 found %2 friendly %5 units, %3 enemy %6 units and %4 enemy %7 units", _marker, _defenderUnitCount, _enemy1UnitCount, _enemy2UnitCount, _side, _enemy1, _enemy2);

// Gang Warfare: Check if town has cache requirement
private _requiresCaches = false;
private _cachesClear = false;

if (_marker in citiesX) then {
    private _cachesTotal = missionNamespace getVariable [format ["%1_cachesTotal", _marker], 0];
    
    if (_cachesTotal > 0) then {
        // Town has caches that must be destroyed
        _requiresCaches = true;
        _cachesClear = missionNamespace getVariable [format ["%1_cachesClear", _marker], false];
    };
};

// Gang Warfare: Instant capture if all caches destroyed AND defenders eliminated
if (_requiresCaches && _cachesClear && _defenderUnitCount < 0.5) then {
    private _winner = if (_enemy1UnitCount > _enemy2UnitCount) then {_enemy1} else {_enemy2};
    
    // Instant capture - all caches destroyed and no defenders
    Info_2("Instant capture of %1 by %2 - all caches destroyed and no defenders", _marker, _winner);
    
    // Gang Warfare: Trigger police response scaled by heat level (spawn directly like Rivals)
    if (_winner != sideUnknown && {_side != sideUnknown}) then {
        [_markerPos] spawn {
            params ["_pos"];
            sleep (30 + random 30);
            
            private _heatLevel = aggressionLevelPolice;
            
            // Scale response by heat: 0-1 = 1 Sentry, 2-3 = 1-2 Fireteam, 4-5 = 2-3 Squad + vehicles
            private _squadCount = call {
                if (_heatLevel <= 1) exitWith { 1 };
                if (_heatLevel <= 3) exitWith { 1 + floor (random 2) }; // 1-2 squads
                2 + floor (random 2) // 2-3 squads at high heat
            };
            
            private _groupArrayName = call {
                if (_heatLevel <= 1) exitWith { "groupsSWATSentry" };
                if (_heatLevel <= 3) exitWith { "groupsSWATFireteam" };
                "groupsSWATSquad"
            };
            
            private _spawnVehicles = (_heatLevel >= 4);
            
            for "_i" from 1 to _squadCount do {
                private _spawnPos = [_pos, 200, 400, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
                
                private _vehicle = objNull;
                if (_spawnVehicles && {random 100 < 50}) then {
                    private _vehType = selectRandom (A3A_faction_riv get "vehiclesPolice");
                    if (_vehType != "" && {!isNil "_vehType"}) then {
                        _vehicle = ([_spawnPos, random 360, _vehType, Rivals] call A3A_fnc_RivalsSpawnVehicle) select 0;
                    };
                };
                
                private _groupType = selectRandom (A3A_faction_riv get _groupArrayName);
                private _group = [_spawnPos, Rivals, _groupType] call A3A_fnc_RivalsSpawnGroup;
                
                {[_x] call A3A_fnc_NATOinit} forEach units _group;
                
                if (!isNull _vehicle) then {
                    [_group, _vehicle, _pos] spawn {
                        params ["_grp", "_veh", "_targetPos"];
                        (units _grp) select [0, 3] apply {_x moveInAny _veh};
                        [_grp, "Vehicle_Patrol", 50, 150, 250, false, _targetPos, false] call A3A_fnc_patrolLoop;
                    };
                } else {
                    [_group, "Patrol_Area", 50, 150, 250, false, _pos, false] call A3A_fnc_patrolLoop;
                };
                
                sleep 10;
            };
        };
    };
    
    [_winner,_marker] remoteExec ["A3A_fnc_markerChange",2];
} else {
    if (_enemy1UnitCount > 3 * _defenderUnitCount || {_enemy2UnitCount > 3 * _defenderUnitCount}) then
    {
        private _winner = if (_enemy1UnitCount > _enemy2UnitCount) then {_enemy1} else {_enemy2};
        
        // Gang Warfare: If caches required, check if they're destroyed
        if (_requiresCaches && !_cachesClear) then {
            // Caches still standing - cannot capture yet via numerical superiority
            if (_winner == teamPlayer) then {
                // Notify player they need to destroy caches first
                private _cachesDestroyed = missionNamespace getVariable [format ["%1_cachesDestroyed", _marker], 0];
                private _cachesTotal = missionNamespace getVariable [format ["%1_cachesTotal", _marker], 0];
                private _remaining = _cachesTotal - _cachesDestroyed;
                
                [
                    "TaskFailed",
                    [
                        "Cannot Capture",
                        format ["Destroy all weapon caches to capture %1. %2 caches remaining.", [_marker] call A3A_fnc_localizar, _remaining]
                    ]
                ] remoteExec ["BIS_fnc_showNotification", teamPlayer];
            };
            
            private _cachesRemaining = (missionNamespace getVariable [format ["%1_cachesTotal", _marker], 0]) - (missionNamespace getVariable [format ["%1_cachesDestroyed", _marker], 0]);
            Debug_2("Cannot capture %1 - %2 caches still standing", _marker, _cachesRemaining);
        } else {
            // Instant capture - either no caches or caches destroyed + 3:1 superiority
            Info_2("Instant capture of %1 by %2 - numerical superiority achieved", _marker, _winner);
            
            // Gang Warfare: Trigger police response scaled by heat (spawn directly like Rivals)
            if (_winner != sideUnknown && {_side != sideUnknown}) then {
                [_markerPos] spawn {
                    params ["_pos"];
                    sleep (45 + random 45);
                    
                    private _heatLevel = aggressionLevelPolice;
                    
                    // Scale response: 0-1 = 1-2 Sentry, 2-3 = 2-3 Fireteam, 4-5 = 3-4 Squad + vehicles
                    private _squadCount = call {
                        if (_heatLevel <= 1) exitWith { 1 + floor (random 2) }; // 1-2 squads
                        if (_heatLevel <= 3) exitWith { 2 + floor (random 2) }; // 2-3 squads
                        3 + floor (random 2) // 3-4 squads at high heat
                    };
                    
                    private _groupArrayName = call {
                        if (_heatLevel <= 1) exitWith { "groupsSWATSentry" };
                        if (_heatLevel <= 3) exitWith { "groupsSWATFireteam" };
                        "groupsSWATSquad"
                    };
                    
                    private _spawnVehicles = (_heatLevel >= 4);
                    
                    for "_i" from 1 to _squadCount do {
                        private _spawnPos = [_pos, 200, 400, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
                        
                        private _vehicle = objNull;
                        if (_spawnVehicles && {random 100 < 60}) then {
                            private _vehType = selectRandom (A3A_faction_riv get "vehiclesPolice");
                            if (_vehType != "" && {!isNil "_vehType"}) then {
                                _vehicle = ([_spawnPos, random 360, _vehType, Rivals] call A3A_fnc_RivalsSpawnVehicle) select 0;
                            };
                        };
                        
                        private _groupType = selectRandom (A3A_faction_riv get _groupArrayName);
                        private _group = [_spawnPos, Rivals, _groupType] call A3A_fnc_RivalsSpawnGroup;
                        
                        {[_x] call A3A_fnc_NATOinit} forEach units _group;
                        
                        if (!isNull _vehicle) then {
                            [_group, _vehicle, _pos] spawn {
                                params ["_grp", "_veh", "_targetPos"];
                                (units _grp) select [0, 3] apply {_x moveInAny _veh};
                                [_grp, "Vehicle_Patrol", 50, 150, 250, false, _targetPos, false] call A3A_fnc_patrolLoop;
                            };
                        } else {
                            [_group, "Patrol_Area", 50, 150, 250, false, _pos, false] call A3A_fnc_patrolLoop;
                        };
                        
                        sleep 10;
                    };
                };
            };
            
            [_winner,_marker] remoteExec ["A3A_fnc_markerChange",2];
        };
    };
};
zoneCheckInProgress = false;
