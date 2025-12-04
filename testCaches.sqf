// Debug script to test cache spawning
// Execute in debug console: [] execVM "testCaches.sqf";

if (!isServer) exitWith {hint "Run this on server only"};

private _nearestCity = [citiesX, player] call BIS_fnc_nearestPosition;
hint format ["Testing cache spawn in %1", [_nearestCity] call A3A_fnc_localizar];

// Force the city to enemy control if needed
if (sidesX getVariable [_nearestCity, sideUnknown] == teamPlayer) then {
    sidesX setVariable [_nearestCity, Occupants, true];
    hint format ["Changed %1 to Occupants control", [_nearestCity] call A3A_fnc_localizar];
};

// Spawn caches
private _side = sidesX getVariable [_nearestCity, sideUnknown];
private _caches = [_nearestCity, _side] call A3A_fnc_spawnTownCaches;

hint format ["Spawned %1 caches", count _caches];

// Initialize each cache
{
    [_x] call A3A_fnc_initTownCache;
} forEach _caches;

// Show cache info
private _total = missionNamespace getVariable [format ["%1_cachesTotal", _nearestCity], 0];
private _destroyed = missionNamespace getVariable [format ["%1_cachesDestroyed", _nearestCity], 0];

hint format ["Cache Test Complete:\n%1 total caches\n%2 destroyed\nTown: %3", _total, _destroyed, [_nearestCity] call A3A_fnc_localizar];

// Mark all caches on map for testing
{
    private _mkr = createMarker [format ["debugCache_%1", _forEachIndex], getPosATL _x];
    _mkr setMarkerType "mil_box";
    _mkr setMarkerColor "ColorRed";
    _mkr setMarkerText format ["Cache %1", _forEachIndex + 1];
} forEach _caches;
