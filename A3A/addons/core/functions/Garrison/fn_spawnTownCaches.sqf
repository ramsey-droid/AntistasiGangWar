#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

/*
    Author: [Your Name]
    Description:
        Spawns weapon caches in a town controlled by a gang faction.
        Caches must be destroyed before the town can be captured.

    Arguments:
    0. <STRING> Marker name of the town
    1. <SIDE> Side that controls the town (Occupants or Invaders)

    Return Value:
    <ARRAY> Array of spawned cache objects

    Scope: Server
    Environment: Any
    Public: No
*/

params ["_marker", "_side"];

if (!isServer) exitWith {[]};

private _markerPos = getMarkerPos _marker;
private _caches = [];

// Determine number of caches based on town size
// Gang Warfare: Always spawn exactly 5 caches per town for consistent gameplay
private _cacheCount = 5;

Debug_3("Spawning %1 caches in %2 for side %3", _cacheCount, _marker, str _side);

// Find suitable buildings for cache placement
private _radius = ((markerSize _marker select 0) + (markerSize _marker select 1)) / 2;
private _buildings = nearestObjects [_markerPos, ["House"], _radius] select {
    !((typeOf _x) in A3A_buildingBlacklist) &&
    {count ([_x] call BIS_fnc_buildingPositions) > 2}
};

if (count _buildings < _cacheCount) then {
    Warning_3("Not enough buildings in %1 for %2 caches, found only %3 buildings", _marker, _cacheCount, count _buildings);
    _cacheCount = (count _buildings) max 1;
};

// Spawn caches in random buildings
private _usedBuildings = [];
for "_i" from 1 to _cacheCount do {
    // Select random unused building
    private _availableBuildings = _buildings select {!(_x in _usedBuildings)};
    if (count _availableBuildings == 0) exitWith {
        Warning_1("Ran out of buildings for caches in %1", _marker);
    };
    
    private _building = selectRandom _availableBuildings;
    _usedBuildings pushBack _building;
    
    // Get random position inside building
    private _positions = [_building] call BIS_fnc_buildingPositions;
    if (count _positions == 0) then {
        _positions = [getPosATL _building];
    };
    private _cachePos = selectRandom _positions;
    
    // Create cache object - use weapon boxes
    private _cacheType = selectRandom [
        "Box_East_Wps_F",
        "Box_NATO_Wps_F",
        "Box_IND_Wps_F",
        "B_supplyCrate_F"
    ];
    
    private _cache = _cacheType createVehicle [0,0,0];
    _cache setPosATL _cachePos;
    _cache setDir (random 360);
    
    // Make cache indestructible by random damage
    _cache allowDamage false;
    
    // Mark as gang cache
    _cache setVariable ["A3A_townCache", true, true];
    _cache setVariable ["A3A_cacheTown", _marker, true];
    _cache setVariable ["A3A_cacheSide", _side, true];
    _cache setVariable ["A3A_cacheIndex", _i, true];
    
    // Add weapons/ammo to make it look like a weapon cache
    clearWeaponCargoGlobal _cache;
    clearMagazineCargoGlobal _cache;
    clearItemCargoGlobal _cache;
    clearBackpackCargoGlobal _cache;
    
    private _faction = Faction(_side);
    private _rifles = _faction get "rifles";
    private _mags = _faction get "magazines";
    
    if (count _rifles > 0) then {
        _cache addWeaponCargoGlobal [selectRandom _rifles, 5 + (random 5)];
    };
    if (count _mags > 0) then {
        _cache addMagazineCargoGlobal [selectRandom _mags, 10 + (random 10)];
    };
    
    _caches pushBack _cache;
    
    Debug_3("Spawned cache #%1 for %2 at %3", _i, _marker, _cachePos);
};

// Store cache info on server
missionNamespace setVariable [format ["%1_caches", _marker], _caches, true];
missionNamespace setVariable [format ["%1_cachesTotal", _marker], count _caches, true];
missionNamespace setVariable [format ["%1_cachesDestroyed", _marker], 0, true];
missionNamespace setVariable [format ["%1_cachesClear", _marker], false, true];

Info_2("Spawned %1 caches in %2", count _caches, _marker);

_caches
