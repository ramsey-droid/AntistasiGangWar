/*
Gang Warfare: Police Response System
    Spawns police (using Rivals faction template) as a dynamic response force during gang conflicts.
    Police will oppose whichever side is currently attacking/causing trouble.

Arguments:
    0. <POSITION> Position of the conflict
    1. <SIDE> Attacking side (police will oppose this side)
    2. <NUMBER> Response level (1-5, determines force size)

Return Value:
    <ARRAY> [Groups spawned, Vehicles spawned]

Scope: Server
Environment: Any
Public: Yes

Example:
    [_position, teamPlayer, 3] call A3A_fnc_policeResponse;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if (!isServer) exitWith {[[], []]};

params ["_position", "_attackingSide", ["_responseLevel", 1]];

_responseLevel = (_responseLevel min 5) max 1;

// Police use Rivals faction template for equipment/units
private _policeFaction = A3A_faction_riv;

// Police randomly side with either gang (50/50 chance)
// This prevents both gangs from getting police support simultaneously
private _policeSide = selectRandom [Occupants, Invaders];

private _groups = [];
private _vehicles = [];

// Scale response with war tier (0-10) - police get more serious as gang war escalates
// Base response level, then add tier bonus
private _tierBonus = floor (tierWar / 3); // +0 at tier 0-2, +1 at tier 3-5, +2 at tier 6-8, +3 at tier 9-10
_responseLevel = (_responseLevel + _tierBonus) min 5;

// Determine response force size based on response level
private _squadCount = _responseLevel;
private _vehicleCount = (_responseLevel - 1) max 0;

// Select appropriate group types based on war tier and response level
// Tier 0-3: Basic patrol units
// Tier 4-6: Mixed patrol and tactical units
// Tier 7-10: SWAT/Special response units
private _groupPool = call {
    if (tierWar >= 7) exitWith {
        // SWAT response - use dedicated SWAT groups if available, otherwise fall back to squads
        private _swatSquads = _policeFaction getOrDefault ["groupsSWATSquad", []];
        private _swatFireteams = _policeFaction getOrDefault ["groupsSWATFireteam", []];
        private _swatSentry = _policeFaction getOrDefault ["groupsSWATSentry", []];
        
        if (count _swatSquads > 0) then {
            _swatSquads + _swatFireteams + _swatSentry
        } else {
            (_policeFaction get "groupsSquad") // Fallback to regular squads
        }
    };
    if (tierWar >= 4) exitWith {
        ((_policeFaction get "groupsSquad") + (_policeFaction get "groupsFireteam") + (_policeFaction get "groupsSentry")) // Mixed response (tier 4-6)
    };
    // Tier 0-3: Basic patrol
    ((_policeFaction get "groupsFireteam") + (_policeFaction get "groupsSentry"))
};

// Select vehicle types based on war tier
// Tier 0-3: Patrol cars
// Tier 4-6: Armed vehicles
// Tier 7-10: Armored/SWAT vehicles
private _vehiclePool = call {
    if (tierWar >= 7) exitWith {
        ((_policeFaction get "vehiclesRivalsAPCs") + (_policeFaction get "vehiclesRivalsTanks")) // Heavy response (tier 7-10)
    };
    if (tierWar >= 4) exitWith {
        ((_policeFaction get "vehiclesRivalsLightArmed") + (_policeFaction get "vehiclesRivalsAPCs")) // Armed units (tier 4-6)
    };
    // Tier 0-3: Basic patrol vehicles
    ((_policeFaction get "vehiclesRivalsCars") + (_policeFaction get "vehiclesRivalsLightArmed"))
};

// Spawn police squads
for "_i" from 1 to _squadCount do {
    private _groupType = selectRandom _groupPool;
    private _spawnPos = [_position, 150, 400, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
    
    private _group = [_spawnPos, _policeSide, _groupType] call A3A_fnc_RivalsSpawnGroup;
    
    if (!isNull _group) then {
        _groups pushBack _group;
        
        // Set police behavior
        _group setBehaviourStrong "AWARE";
        
        // Make police hostile to the attacking side
        {
            private _attacker = _x;
            {
                _x reveal [_attacker, 4];
                _attacker reveal [_x, 4];
            } forEach (units _group);
        } forEach (allUnits select {side _x == _attackingSide && {alive _x} && {_x distance _position < 500}});
        
        // Order police to assault the conflict area
        [_group, "Patrol_Attack", 0, 200, 500, true, _position, true] call A3A_fnc_patrolLoop;
        
        // Mark as police responder
        _group setVariable ["A3A_policeResponse", true, true];
        _group setVariable ["A3A_policeResponseTime", time, true];
        _group setVariable ["A3A_policeResponseTarget", _attackingSide, true];
    };
};

// Spawn police vehicles
for "_i" from 1 to _vehicleCount do {
    if (count _vehiclePool == 0) exitWith {};
    
    private _vehType = selectRandom _vehiclePool;
    private _spawnPos = [_position, 200, 500, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
    
    private _vehicleData = [_spawnPos, 0, _vehType, _policeSide] call A3A_fnc_RivalsSpawnVehicle;
    private _vehicle = _vehicleData select 0;
    private _vehicleGroup = _vehicleData select 2;
    
    if (!isNull _vehicle) then {
        _vehicles pushBack _vehicle;
        _groups pushBack _vehicleGroup;
        
        [_vehicle, _policeSide] call A3A_fnc_AIVEHinit;
        _vehicleGroup setBehaviourStrong "AWARE";
        
        // Send vehicle to patrol conflict area
        [_vehicleGroup, "Patrol_Area", 0, 200, 500, true, _position, true] call A3A_fnc_patrolLoop;
        
        _vehicle setVariable ["A3A_policeResponse", true, true];
        _vehicleGroup setVariable ["A3A_policeResponse", true, true];
        _vehicleGroup setVariable ["A3A_policeResponseTime", time, true];
        _vehicleGroup setVariable ["A3A_policeResponseTarget", _attackingSide, true];
    };
};

// Cleanup after conflict ends (15-20 minutes) or when far from players
[_groups, _vehicles, _position] spawn {
    params ["_groups", "_vehicles", "_position"];
    
    private _cleanupTime = time + 900 + random 300; // 15-20 minutes from now
    
    // Continuous distance check loop
    while {time < _cleanupTime} do {
        sleep 60; // Check every minute
        
        // Despawn if all players are far away (>1500m)
        private _nearbyPlayers = allPlayers select {_x distance _position < 1500};
        if (_nearbyPlayers isEqualTo []) exitWith {
            {
                if (!isNull _x) then {
                    {
                        deleteVehicle _x;
                    } forEach (units _x);
                    deleteGroup _x;
                };
            } forEach _groups;
            
            {
                if (!isNull _x) then {
                    deleteVehicle _x;
                };
            } forEach _vehicles;
            
            Info("Police response despawned - no players nearby");
        };
    };
    
    // Time-based cleanup if still active
    // Check if combat is still active
    private _combatActive = false;
    {
        if (!isNull _x) then {
            {
                if (behaviour _x == "COMBAT") exitWith { _combatActive = true };
            } forEach (units _x);
        };
        if (_combatActive) exitWith {};
    } forEach _groups;
    
    // Despawn if no combat and no players nearby
    if (!_combatActive && {{_x distance _position < 600} count allPlayers == 0}) then {
        {
            if (!isNull _x) then {
                {
                    deleteVehicle _x;
                } forEach (units _x);
                deleteGroup _x;
            };
        } forEach _groups;
        
        {
            if (!isNull _x) then {
                deleteVehicle _x;
            };
        } forEach _vehicles;
        
        Info("Police response despawned - cleanup timer expired");
    };
};

[_groups, _vehicles]
