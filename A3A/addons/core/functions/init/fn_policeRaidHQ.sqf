#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

/*
    Author: Gang Warfare Team
    Description:
        Police raid on gang hideout when heat reaches maximum
        SWAT teams and tactical units assault the HQ

    Arguments:
    0. <STRING> Raid type (optional, defaults to "POLICE_RAID")

    Return Value:
    <BOOL> Success

    Scope: Server
    Environment: Spawned
*/

if (!isServer) exitWith {false};

params [["_raidType", "POLICE_RAID"]];

private _hqPos = markerPos "Synd_HQ";

Info("Launching police raid on gang hideout");

forcedSpawn pushBack "Synd_HQ"; publicVariable "forcedSpawn";

private _taskId = "POLICE_RAID_" + str A3A_taskCount;
[
    [teamPlayer,civilian],
    _taskId,
    [
        "Police are raiding the hideout! SWAT teams incoming!",
        "Police Raid",
        "Synd_HQ"
    ],
    _hqPos,
    true,
    10,
    true,
    "Defend",
    true
] call BIS_fnc_taskCreate;

[_taskId, "DEF_HQ", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

// Police notification
[petros, "alert", "POLICE RAID! SWAT teams moving in on our location!"] remoteExec ["A3A_fnc_commsMP", 0];

// Spawn SWAT teams
private _numTeams = 2 + floor(random 3); // 2-4 SWAT teams
private _policeGroups = [];
private _policeUnits = [];

for "_i" from 1 to _numTeams do {
    private _spawnPos = _hqPos getPos [150 + random 100, random 360];
    private _road = _spawnPos nearRoads 100;
    if (count _road > 0) then {
        _spawnPos = getPos (selectRandom _road);
    };
    
    private _group = createGroup Occupants;
    _policeGroups pushBack _group;
    
    // SWAT team composition
    for "_j" from 1 to (4 + floor(random 3)) do {
        private _unitType = selectRandom (A3A_faction_occ get "groupPolice");
        private _unit = [_group, _unitType, _spawnPos, [], 0, "FORM"] call A3A_fnc_createUnit;
        [_unit] call A3A_fnc_NATOinit;
        _unit setSkill 0.6; // SWAT are skilled
        _policeUnits pushBack _unit;
    };
    
    // Give them assault orders
    private _wp = _group addWaypoint [_hqPos, 0];
    _wp setWaypointType "SAD";
    _wp setWaypointBehaviour "COMBAT";
    _wp setWaypointCombatMode "RED";
    
    sleep 1;
};

// Spawn police vehicles
private _policeVehicles = [];
for "_i" from 1 to (1 + floor(random 2)) do {
    private _spawnPos = _hqPos getPos [200 + random 50, random 360];
    private _road = _spawnPos nearRoads 100;
    if (count _road > 0) then {
        _spawnPos = getPos (selectRandom _road);
    };
    
    private _vehType = selectRandom (A3A_faction_occ get "vehiclesPolice");
    private _vehicle = createVehicle [_vehType, _spawnPos, [], 0, "NONE"];
    _policeVehicles pushBack _vehicle;
};

// Wait for raid to finish
private _raidEndTime = time + 1200; // 20 minute max
waitUntil {
    sleep 10;
    ({alive _x} count _policeUnits < count _policeUnits * 0.3)
    or (!alive petros)
    or (time > _raidEndTime)
};

if ({alive _x} count _policeUnits < count _policeUnits * 0.3) then {
    Info("Police raid repelled");
    [_taskId, "DEF_HQ", "SUCCEEDED"] call A3A_fnc_taskSetState;
    [petros, "hint", "Police raid repelled! They're backing off... for now."] remoteExec ["A3A_fnc_commsMP", 0];
    
    // Rewards for defending
    {
        [15, _x] call A3A_fnc_addScorePlayer;
        [200, _x] call A3A_fnc_addMoneyPlayer;
    } forEach (call SCRT_fnc_misc_getRebelPlayers);
    
    [20, theBoss] call A3A_fnc_addScorePlayer;
    [300, theBoss, true] call A3A_fnc_addMoneyPlayer;
    
    // Reduce police heat slightly after successful defense
    [-1, "Raid repelled"] call A3A_fnc_raisePoliceHeat;
} else {
    Info("Police raid succeeded or timed out");
    [_taskId, "DEF_HQ", "FAILED"] call A3A_fnc_taskSetState;
    [petros, "hint", "We barely held them off... they'll be back."] remoteExec ["A3A_fnc_commsMP", 0];
};

sleep 60;
[_taskId, "DEF_HQ", 0] spawn A3A_fnc_taskDelete;

bigAttackInProgress = false; publicVariable "bigAttackInProgress";
forcedSpawn = forcedSpawn - ["Synd_HQ"]; publicVariable "forcedSpawn";

// Cleanup
{deleteVehicle _x} forEach (_policeUnits select {alive _x});
{deleteGroup _x} forEach _policeGroups;
{deleteVehicle _x} forEach _policeVehicles;

true;
