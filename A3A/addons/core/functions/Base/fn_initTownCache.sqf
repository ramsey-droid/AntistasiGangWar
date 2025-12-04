/*
Gang Warfare: Initialize Town Cache
    Adds event handlers to a cache object to detect destruction and handle rewards.

Arguments:
    0. <OBJECT> Cache object

Return Value:
    <NIL>

Scope: Server
Environment: Any
Public: No

Example:
    [_cache] call A3A_fnc_initTownCache;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if (!isServer) exitWith {};

params ["_cache"];

if (!(_cache getVariable ["A3A_townCache", false])) exitWith {
    Error("Object is not a town cache!")
    false
};

private _marker = _cache getVariable ["A3A_cacheMarker", ""];
private _side = _cache getVariable ["A3A_cacheSide", sideUnknown];

if (_marker == "" || _side == sideUnknown) exitWith {
    Error("Cache has invalid marker or side data!");
};

// Add killed event handler
_cache addEventHandler ["Killed", {
    params ["_cache", "_killer"];
    
    private _marker = _cache getVariable ["A3A_cacheMarker", ""];
    private _side = _cache getVariable ["A3A_cacheSide", sideUnknown];
    
    if (_marker == "") exitWith {};
    
    // Increment destruction counter
    private _destroyed = missionNamespace getVariable [format ["%1_cachesDestroyed", _marker], 0];
    private _total = missionNamespace getVariable [format ["%1_cachesTotal", _marker], 0];
    _destroyed = _destroyed + 1;
    missionNamespace setVariable [format ["%1_cachesDestroyed", _marker], _destroyed, true];
    
    // Faction name for messages
    private _faction = Faction(_side);
    private _factionName = _faction get "name";
    
    // Notify players
    private _remaining = _total - _destroyed;
    if (_remaining > 0) then {
        [
            "TaskSucceeded",
            [
                "Cache Destroyed",
                format ["Weapon cache destroyed! %1 remaining in %2", _remaining, [_marker] call A3A_fnc_localizar]
            ]
        ] remoteExec ["BIS_fnc_showNotification", teamPlayer];
    } else {
        [
            "TaskSucceeded", 
            [
                "All Caches Destroyed",
                format ["All weapon caches destroyed in %1! Eliminate remaining defenders to capture.", [_marker] call A3A_fnc_localizar]
            ]
        ] remoteExec ["BIS_fnc_showNotification", teamPlayer];
    };
    
    // Rewards per cache
    private _cashReward = 500; // Base reward
    private _bossReward = 300;
    
    {
        [_cashReward, _x] call A3A_fnc_addMoneyPlayer;
    } forEach (call SCRT_fnc_misc_getRebelPlayers);
    [_bossReward, theBoss, true] call A3A_fnc_addMoneyPlayer;
    
    // Increase police aggression
    [Rivals, 10, 30] remoteExec ["A3A_fnc_addPoliceAggression", 2];
    
    // Trigger police response scaled by heat level (spawn directly like Rivals)
    private _cachePos = getPosATL _cache;
    [_cachePos] spawn {
        params ["_pos"];
        sleep (60 + random 60);
        
        private _heatLevel = aggressionLevelPolice;
        
        // Cache destruction gets serious response: Heat 0-1 = 2 Sentry, 2-3 = 2-3 Fireteam, 4-5 = 3-4 Squad + vehicles
        private _squadCount = call {
            if (_heatLevel <= 1) exitWith { 2 };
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
            if (_spawnVehicles && {random 100 < 70}) then {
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
    
    // Spawn investigation patrol
    private _patrolPos = getPosATL _cache;
    [_patrolPos, _side, 2] spawn {
        params ["_pos", "_side", "_delay"];
        sleep (30 + random 30); // Delay before patrol arrives
        
        if (_side == sideUnknown) exitWith {};
        
        private _faction = Faction(_side);
        
        // Use SWAT groups for Rivals faction (police)
        private _groupTypesArray = _faction get "groupsSWATSentry";
        
        if (!isNil "_groupTypesArray" && {count _groupTypesArray > 0}) then {
            private _groupType = selectRandom _groupTypesArray;
            private _group = [_pos, _side, _groupType] call A3A_fnc_spawnGroup;
            
            if (!isNull _group) then {
                {[_x] call A3A_fnc_NATOinit} forEach units _group;
                [_group, "Patrol_Area", 25, 100, 200, false, [], false] call A3A_fnc_patrolLoop;
                
                Info("Spawned investigation patrol for destroyed cache");
            };
        } else {
            Error_1("No SWAT patrol groups available for side %1", str _side);
        };
    };
    
    Info_3("Cache destroyed in %1, %2/%3 remaining", _marker, _remaining, _total);
    
    // Check if all caches destroyed - trigger zone check
    if (_remaining <= 0) then {
        // Mark that caches are cleared
        missionNamespace setVariable [format ["%1_cachesClear", _marker], true, true];
        
        // Trigger immediate zone check to see if town can be captured
        [_marker, _side] spawn {
            params ["_marker", "_side"];
            sleep 5; // Small delay to let units settle
            [_marker, _side] call A3A_fnc_zoneCheck;
        };
    };
}];

// Add damage modifier to make caches tougher
_cache addEventHandler ["HandleDamage", {
    params ["_cache", "", "_damage", "_source", "_projectile", "", "_instigator"];
    
    // Caches have reduced damage from small arms, require explosives or sustained fire
    private _damageMultiplier = 1.0;
    
    // Check projectile type
    if (_projectile != "") then {
        private _ammo = getText (configFile >> "CfgAmmo" >> _projectile >> "simulation");
        
        switch (_ammo) do {
            case "shotShell";
            case "shotBullet": {
                _damageMultiplier = 0.3; // Shotguns weak against caches
            };
            case "shotRocket";
            case "shotMissile";
            case "shotRocketLight": {
                _damageMultiplier = 2.0; // Rockets/missiles very effective
            };
            case "shotGrenade";
            case "shotMine": {
                _damageMultiplier = 1.5; // Explosives effective
            };
            default {
                _damageMultiplier = 0.7; // Bullets somewhat effective
            };
        };
    };
    
    _damage * _damageMultiplier
}];

nil
