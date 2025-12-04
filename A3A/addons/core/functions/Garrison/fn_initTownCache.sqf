#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

/*
    Author: [Your Name]
    Description:
        Initializes a weapon cache with event handlers for destruction detection.
        When destroyed, gives rewards and updates town cache status.

    Arguments:
    0. <OBJECT> The cache object to initialize

    Return Value:
    <BOOL> Success

    Scope: Server
    Environment: Any
    Public: No
*/

params ["_cache"];

if (!isServer) exitWith {false};
if (isNull _cache) exitWith {false};

private _marker = _cache getVariable ["A3A_cacheTown", ""];
private _side = _cache getVariable ["A3A_cacheSide", sideUnknown];
private _index = _cache getVariable ["A3A_cacheIndex", 0];

if (_marker == "") exitWith {
    Error_1("Cache %1 has no town marker assigned", _cache);
    false
};

Debug_3("Initializing cache #%1 for town %2, side %3", _index, _marker, str _side);

// Wait before making cache destructible to prevent spawn damage
sleep 10;

// Make cache destructible now
_cache allowDamage true;

// Add killed event handler
_cache addEventHandler ["Killed", {
    params ["_cache", "_killer"];
    
    private _marker = _cache getVariable ["A3A_cacheTown", ""];
    private _side = _cache getVariable ["A3A_cacheSide", sideUnknown];
    private _index = _cache getVariable ["A3A_cacheIndex", 0];
    
    if (_marker == "") exitWith {};
    
    // Update cache destruction count
    private _destroyed = missionNamespace getVariable [format ["%1_cachesDestroyed", _marker], 0];
    private _total = missionNamespace getVariable [format ["%1_cachesTotal", _marker], 0];
    _destroyed = _destroyed + 1;
    missionNamespace setVariable [format ["%1_cachesDestroyed", _marker], _destroyed, true];
    
    private _remaining = _total - _destroyed;
    
    Info_4("Cache #%1 destroyed in %2. %3/%4 caches destroyed", _index, _marker, _destroyed, _total);
    
    // Check if all caches destroyed
    if (_remaining <= 0) then {
        missionNamespace setVariable [format ["%1_cachesClear", _marker], true, true];
        
        // Notify players
        [
            "TaskSucceeded",
            [
                "All Caches Destroyed",
                format ["All weapon caches destroyed in %1! You can now capture this territory.", [_marker] call A3A_fnc_localizar]
            ]
        ] remoteExec ["BIS_fnc_showNotification", teamPlayer];
        
        Info_1("All caches destroyed in %1 - town can now be captured", _marker);
    } else {
        // Notify remaining caches
        [
            "TaskSucceeded",
            [
                "Cache Destroyed",
                format ["Weapon cache destroyed! %1 caches remaining in %2.", _remaining, [_marker] call A3A_fnc_localizar]
            ]
        ] remoteExec ["BIS_fnc_showNotification", teamPlayer];
    };
    
    // Reward players who destroyed it
    private _rewardPlayers = [];
    if (!isNull _killer) then {
        if (isPlayer _killer) then {
            _rewardPlayers pushBack _killer;
        } else {
            // Check if AI belongs to player
            if (isPlayer (leader group _killer)) then {
                _rewardPlayers pushBack (leader group _killer);
            };
        };
    };
    
    // Add nearby players who contributed
    private _nearbyPlayers = allPlayers select {
        _x distance _cache < 100 &&
        {side group _x == teamPlayer}
    };
    {
        if (!(_x in _rewardPlayers)) then {
            _rewardPlayers pushBack _x;
        };
    } forEach _nearbyPlayers;
    
    // Give rewards
    {
        [25, _x] call A3A_fnc_addScorePlayer;
        [500, _x] call A3A_fnc_addMoneyPlayer;
    } forEach _rewardPlayers;
    
    // Boss cut
    [10, theBoss] call A3A_fnc_addScorePlayer;
    [300, theBoss, true] call A3A_fnc_addMoneyPlayer;
    
    // Gang Warfare: Increase enemy gang aggression for destroying their weapons
    if (_side == Occupants) then {
        [Occupants, 10, 60] remoteExec ["A3A_fnc_addAggression", 2];
    } else {
        [Invaders, 10, 60] remoteExec ["A3A_fnc_addAggression", 2];
    };
    
    // Increase police aggression
    [A3A_faction_riv, 10, 30] remoteExec ["A3A_fnc_addAggression", 2];
    
    // Spawn police investigation patrol
    [getPosATL _cache] spawn {
        params ["_pos"];
        
        sleep (60 + random 120); // 1-3 minutes delay
        
        private _policeGroup = createGroup A3A_faction_riv;
        private _policeType = Faction(A3A_faction_riv) get "groupPolice";
        
        private _spawnPos = [_pos, 200, 400, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
        private _police = [_spawnPos, A3A_faction_riv, _policeType] call A3A_fnc_spawnGroup;
        
        if (!isNull _police) then {
            {[_x, ""] call A3A_fnc_NATOinit} forEach units _police;
            _police move _pos;
            
            [
                "TaskAssigned",
                [
                    "Police Investigation",
                    "Police units are investigating the cache destruction!"
                ]
            ] remoteExec ["BIS_fnc_showNotification", teamPlayer];
            
            Info("Police investigation patrol spawned for cache destruction");
        };
    };
}];

// Add marker for players to find cache
if (isMultiplayer) then {
    // In MP, only show marker when players get close
    [_cache, _marker] spawn {
        params ["_cache", "_marker"];
        
        waitUntil {
            sleep 5;
            (!alive _cache) ||
            {({_x distance _cache < 150 && {side group _x == teamPlayer}} count allPlayers) > 0}
        };
        
        if (alive _cache) then {
            private _cacheMarker = createMarker [format ["cache_%1_%2", _marker, random 1000], getPosATL _cache];
            _cacheMarker setMarkerType "mil_box";
            _cacheMarker setMarkerColor "ColorRed";
            _cacheMarker setMarkerText "Enemy Cache";
            _cacheMarker setMarkerAlpha 0.8;
            
            _cache setVariable ["A3A_cacheMarker", _cacheMarker, true];
            
            waitUntil {sleep 1; !alive _cache};
            
            deleteMarker _cacheMarker;
        };
    };
};

Info_2("Cache #%1 initialized for town %2", _index, _marker);

true
