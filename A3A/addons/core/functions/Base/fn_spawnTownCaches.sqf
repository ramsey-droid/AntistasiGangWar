/*
Gang Warfare: Spawn Town Caches
    Spawns weapon/drug/money caches in a town controlled by a gang.
    Caches must be destroyed to capture the town.

Arguments:
    0. <STRING> Town marker name
    1. <SIDE> Controlling gang side (Occupants or Invaders)

Return Value:
    <ARRAY> Array of spawned cache objects

Scope: Server
Environment: Any
Public: Yes

Example:
    ["town_1", Occupants] call A3A_fnc_spawnTownCaches;
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

if (!isServer) exitWith {};
if (!canSuspend) exitWith {
    _this spawn A3A_fnc_spawnTownCaches;
    []
};

params ["_marker", "_side"];

Info_2("spawnTownCaches called for %1, side %2", _marker, _side)

// Don't spawn caches for player-controlled towns
if (_side == teamPlayer) exitWith {
    Info_1("Not spawning caches for player-controlled town %1", _marker)
    []
};
private _position = getMarkerPos _marker;
private _radius = [_marker] call A3A_fnc_sizeMarker;
private _faction = Faction(_side);

// Determine cache count based on town type and size
private _cacheCount = call {
    if (_marker in citiesX) exitWith {
        if (_radius > 300) exitWith {5}; // Large city
        if (_radius > 200) exitWith {4}; // Medium city
        3 // Small city
    };
    // Towns/villages
    if (_radius > 200) exitWith {3}; // Large town
    2 // Small town/village
};

// Get buildings in town
private _buildings = _position nearObjects ["House", _radius];
_buildings = _buildings select {
    !((typeOf _x) in A3A_buildingBlacklist) &&
    {count (_x buildingPos -1) >= 2} // At least 2 positions
};

if (count _buildings < _cacheCount) then {
    Warning_2("Not enough valid buildings in %1 for %2 caches, reducing count", _marker, _cacheCount)
    _cacheCount = (count _buildings) max 1;
};

// Shuffle and select buildings
_buildings = _buildings call BIS_fnc_arrayShuffle;
private _selectedBuildings = _buildings select [0, _cacheCount];

// Get cache box type from faction
private _cacheType = _faction getOrDefault ["ammobox", "Box_FIA_Support_F"];

private _caches = [];
private _cachePositions = [];

{
    private _building = _x;
    private _buildingPositions = _building buildingPos -1;
    
    // Prefer upper floors (last positions in array)
    private _posIndex = if (count _buildingPositions > 3) then {
        (floor (count _buildingPositions / 2)) + (floor random (count _buildingPositions / 2))
    } else {
        floor random (count _buildingPositions)
    };
    
    private _spawnPos = _buildingPositions select _posIndex;
    
    // Create cache
    private _cache = _cacheType createVehicle [0,0,0];
    _cache setPos _spawnPos;
    _cache setDir (random 360);
    
    // Make cache destructible
    _cache allowDamage true;
    _cache setVariable ["A3A_townCache", true, true];
    _cache setVariable ["A3A_cacheMarker", _marker, true];
    _cache setVariable ["A3A_cacheSide", _side, true];
    
    // Add to cleanup system
    _cache setVariable ["deleteVeh", true, true];
    
    // Add cache to arrays
    _caches pushBack _cache;
    _cachePositions pushBack _spawnPos;
    
    Debug_3("Spawned cache %1/%2 at %3", _forEachIndex + 1, _cacheCount, _spawnPos);
} forEach _selectedBuildings;

// Store cache data on marker
missionNamespace setVariable [format ["%1_cacheObjects", _marker], _caches, true];
missionNamespace setVariable [format ["%1_cachesTotal", _marker], _cacheCount, true];
missionNamespace setVariable [format ["%1_cachesDestroyed", _marker], 0, true];
missionNamespace setVariable [format ["%1_cachePositions", _marker], _cachePositions, true];

Info_2("Spawned %1 caches in %2", count _caches, _marker);

_caches
