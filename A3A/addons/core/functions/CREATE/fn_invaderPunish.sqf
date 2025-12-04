/*
Maintainer: John Jordan
    Create gang retaliation attack on rebel-controlled city
    Gang sends forces to intimidate civilians, damage property, and reassert control
    No mass civilian killings - gang warfare theme with intimidation instead

Scope: Server, although written to work on HCs
Environment: Scheduled, should be spawned

Arguments:
    <STRING> Destination marker (should be town)
    <STRING> Origin marker (should be airbase)
    <SCALAR> Optional, delay in seconds before sending vehicles (Default: Auto-calculated)
*/
#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

private _lowCiv = Faction(civilian) getOrDefault ["attributeLowCiv", false];
private _civNonHuman = Faction(civilian) getOrDefault ["attributeCivNonHuman", false];

if (_lowCiv) exitWith {};
// if (_civNonHuman) exitWith {};

if (!isServer) exitWith { Error("Server-only function miscalled") };

if (areInvadersDefeated) exitWith {
    Info("Invaders had been defeated earlier, aborting punishment.");
};

params ["_mrkDest", "_mrkOrigin", "_delay"];

ServerInfo_2("Launching Gang Retaliation Against %1 from %2", _mrkDest, _mrkOrigin);

// Mostly to prevent fast travel
forcedSpawn pushBack _mrkDest; publicVariable "forcedSpawn";

private _posDest = getMarkerPos _mrkDest;
private _posOrigin = getMarkerPos _mrkOrigin;
private _size = [_mrkDest] call A3A_fnc_sizeMarker;

private _nameDest = [_mrkDest] call A3A_fnc_localizar;
private _taskId = "gangRetaliation" + str A3A_taskCount;
[[teamPlayer,civilian,Occupants],_taskId,[format ["A rival gang is launching a retaliation attack on %1! Defend the territory from hostile takeover.",_nameDest],format ["Gang Retaliation: %1",_nameDest],_mrkDest],_posDest,false,0,true,"Defend",true] call BIS_fnc_taskCreate;
[_taskId, "invaderPunish", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];


if (isNil "_delay") then {
    _delay = 300 + 60 * (markerPos "Synd_HQ" distance2d _posDest) / 2000;            // +1 min per 2km
};

// Create the attacking force
// probably doesn't make much sense to aggro-scale this one as it's not a response
private _vehCount = round (2 + random 1 + A3A_balancePlayerScale);

//params ["_side", "_airbase", "_target", "_resPool", "_vehCount", "_delay", "_modifiers", "_attackType", "_reveal"];
private _data = [Invaders, _mrkOrigin, _mrkDest, "attack", _vehCount, _delay, ["airboost", "specops"]] call A3A_fnc_createAttackForceMixed;
_data params ["_resources", "_vehicles", "_crewGroups", "_cargoGroups"];

// May as well do it properly here
A3A_supportStrikes pushBack [Invaders, "TROOPS", markerPos _mrkDest, time + 1800, 1800, _resources];


// Call up some artillery for intimidation (won't kill many civs, just property damage)
private _artyTargPos = _posDest getPos [_size/3, random 360];
// ["_side", "_target", "_resPool", "_precision", "_reveal", "_delay"];
[Invaders, _artyTargPos, "attack", 0, 0, 0] call A3A_fnc_requestArtillery;


// Spawn rebel defenders (your gang members defending territory)
private _numDefenders = (server getVariable _mrkDest) select 0;
_numDefenders = 4 + round sqrt (_numDefenders);
if (_numDefenders > 30) then {_numDefenders = 30};

private _defenders = [];
private _defenderGroups = [];
private _faction = Faction(teamPlayer);
private _defenderTypes = (_faction get "groupsTierSquads") apply {[_x] call SCRT_fnc_unit_getTiered};

while {count _defenders < _numDefenders} do
{
    private _groupDefender = createGroup teamPlayer;
    _defenderGroups pushBack _groupDefender;
    private _pos = while {true} do {
        private _pos = _posDest getPos [random _size / 2,random 360];
        if (!surfaceIsWater _pos) exitWith { _pos };
    };
    
    // Spawn 2-4 defenders per group
    private _squadSize = 2 + floor(random 3);
    for "_i" from 1 to (_squadSize min (_numDefenders - count _defenders)) do
    {
        private _unitType = selectRandom (flatten _defenderTypes);
        private _defender = [_groupDefender, _unitType, _pos, [], 0, "NONE"] call A3A_fnc_createUnit;
        _defender setSkill 0.5;
        _defenders pushBack _defender;
    };
    [_groupDefender, "Patrol_Defend", 0, 100, -1, true, _pos, false] call A3A_fnc_patrolLoop;
};

// Spawn some civilian vehicles to be destroyed (property damage)
private _civVehicles = [];
private _civVehTypes = A3A_faction_civ get "vehiclesCivCar";
for "_i" from 1 to (3 + floor(random 5)) do {
    private _vehPos = _posDest getPos [random _size / 2, random 360];
    private _roadNear = _vehPos nearRoads 50;
    if (count _roadNear > 0) then {
        _vehPos = getPos (selectRandom _roadNear);
    };
    private _vehicle = createVehicle [selectRandom _civVehTypes, _vehPos, [], 0, "NONE"];
    _civVehicles pushBack _vehicle;
};


// Termination conditions
private _missionExpireTime = time + 2400;
private _missionMinTime = time + 600;
private _soldiers = [];
{ _soldiers append units _x } forEach _cargoGroups;

waitUntil {
    sleep 10;
    ({_x call A3A_fnc_canFight} count _soldiers < count _soldiers / 3)
    or (time > _missionMinTime and ({alive _x} count _defenders < count _defenders / 4))
    or (time > _missionExpireTime)
};

private _fnc_adjustNearCities = {
    params ["_position", "_maxSupport", "_maxDist"];
    {
        private _dist = getMarkerPos _x distance2d _position;
        if (_dist > _maxDist) then { continue };
        private _suppChange = linearConversion [0, _maxDist, _dist, _maxSupport, 0, true];
        [0,_suppChange,_x,false] spawn A3A_fnc_citySupportChange;
    } forEach citiesX;
};

if (({_x call A3A_fnc_canFight} count _soldiers < count _soldiers / 3) or (time > _missionExpireTime)) then {
    Info_1("Gang successfully defended retaliation attack against %1", _mrkDest);
    [_taskId, "invaderPunish", "SUCCEEDED"] call A3A_fnc_taskSetState;
    [_posDest, 30, 3000] call _fnc_adjustNearCities;

    [Occupants, -10, 90] remoteExec ["A3A_fnc_addAggression",2];
    {
        [round (7*tierWar), _x] call A3A_fnc_addScorePlayer;
        [round (75*tierWar), _x] call A3A_fnc_addMoneyPlayer;
    } forEach (call SCRT_fnc_misc_getRebelPlayers);

    [10,theBoss] call A3A_fnc_addScorePlayer;
    [round (100*((tierWar/3) max 1)), theBoss, true] call A3A_fnc_addMoneyPlayer;
    
    // Clean up property damage
    {deleteVehicle _x} forEach _civVehicles;
} else {
    Info_1("Gang lost retaliation attack against %1 - territory intimidated", _mrkDest);
    [_taskId, "invaderPunish", "FAILED"] call A3A_fnc_taskSetState;
    [_posDest, -30, 3000] call _fnc_adjustNearCities;

    // Gang retaliation consequences: property damage, increased aggression, support loss
    private _citypop = (server getVariable _mrkDest) select 0;
    [-2 * _citypop * A3A_balancePlayerScale, Invaders, "attack"] remoteExec ["A3A_fnc_addEnemyResources", 2];
    
    // Destroy civilian vehicles (property damage)
    {
        _x setDamage 1;
        [_x, 3] remoteExec ["A3A_fnc_burnVehicle", 2];
    } forEach _civVehicles;
    
    // Mark territory as intimidated but NOT destroyed (no mass killings in gang warfare)
    // Increase enemy garrison instead of destroying the city
    private _currentGarrison = garrison getVariable [_mrkDest, []];
    private _reinforcements = [];
    private _faction = Faction(Invaders);
    private _gangUnits = (_faction get "groupsTierSquads") apply {[_x] call SCRT_fnc_unit_getTiered};
    
    // Add 8-15 additional gang members to garrison
    for "_i" from 1 to (8 + floor(random 8)) do {
        _reinforcements pushBack (selectRandom (flatten _gangUnits));
    };
    
    garrison setVariable [_mrkDest, _currentGarrison + _reinforcements, true];
    Info_2("Added %1 gang reinforcements to intimidated town %2", count _reinforcements, _mrkDest);
    
    // Flip town to attacker control
    sidesX setVariable [_mrkDest, Invaders, true];
    [_mrkDest] call A3A_fnc_mrkUpdate;
};

sleep 60;
[_taskId, "invaderPunish", 0] spawn A3A_fnc_taskDelete;

bigAttackInProgress = false; publicVariable "bigAttackInProgress";
forcedSpawn = forcedSpawn - [_mrkDest]; publicVariable "forcedSpawn";


// Order remaining aggressor units back to base, hand them to the group despawner
{ [_x] spawn A3A_fnc_VEHDespawner } forEach _vehicles;
{ [_x] spawn A3A_fnc_enemyReturnToBase } forEach _crewGroups + _cargoGroups;

// When the city marker is despawned, get rid of the defenders
waitUntil {sleep 5; (spawner getVariable _mrkDest == 2)};
{deleteVehicle _x} forEach _defenders;
{deleteGroup _x} forEach _defenderGroups;
