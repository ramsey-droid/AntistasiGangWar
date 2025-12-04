#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

params ["_markerX"];

// Gang Warfare: Destroy a jury member's car for intimidation
if (!isServer and hasInterface) exitWith{};

private _difficultX = if (random 10 < tierWar) then {true} else {false};
private _nameDest = [_markerX] call A3A_fnc_localizar;
private _positionX = getMarkerPos _markerX;

// Find a suitable parking spot in the city
private _spawnPos = [_positionX, 50, 150, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;

private _limit = if (_difficultX) then {
	30 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _taskString = format [
	"A jury member's car has been spotted parked in %1. Destroy it to intimidate the justice system and help your gang's operations. Time limit: %2",
	_nameDest,
	_displayTime
];

private _mrkFinal = createMarker [format ["DES_Jury%1", random 100], _spawnPos];
_mrkFinal setMarkerShape "ICON";
_mrkFinal setMarkerType "hd_destroy";
_mrkFinal setMarkerColor "ColorRed";

private _taskId = "DES" + str A3A_taskCount;
[
	[teamPlayer,civilian],
	_taskId,
	[_taskString, "Intimidate Jury", _mrkFinal],
	_spawnPos,
	false,
	0,
	true,
	"Destroy",
	true
] call BIS_fnc_taskCreate;
[_taskId, "DES", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

// Spawn the jury member's civilian car
private _civCarTypes = FactionGet(civ, "vehiclesCivCar");
private _carType = selectRandom _civCarTypes;
private _juryCar = createVehicle [_carType, _spawnPos, [], 0, "NONE"];
_juryCar allowDamage false;
_juryCar setDir (random 360);
_juryCar setVariable ["A3A_juryCarTarget", true, true];
_juryCar lock 2; // Lock the car

// Spawn police guards
private _guardCount = if (_difficultX) then {3} else {2};
private _guardGrp = createGroup Rivals;

for "_i" from 1 to _guardCount do {
	private _guardClass = selectRandom (A3A_faction_riv get "unitPolice");
	private _guardPos = _spawnPos getPos [5 + random 10, random 360];
	private _guard = [_guardGrp, _guardClass, _guardPos, [], 0, "NONE"] call A3A_fnc_createUnit;
};

sleep 3;
_juryCar allowDamage true;

// Guards patrol around the car
[_guardGrp, _spawnPos, 30] call BIS_fnc_taskPatrol;

private _bonus = if (_difficultX) then {2} else {1};

waitUntil {sleep 1; (dateToNumber date > _dateLimitNum) or {not alive _juryCar}};

if (dateToNumber date > _dateLimitNum) then {
	[_taskId, "DES", "FAILED"] call A3A_fnc_taskSetState;
	[-10*_bonus, theBoss] call A3A_fnc_addScorePlayer;
	
	["Mission Failed", "Time ran out before you could destroy the jury member's car."] remoteExec ["A3A_fnc_customHint", teamPlayer];
} else {
	sleep 5;
	[_taskId, "DES", "SUCCEEDED"] call A3A_fnc_taskSetState;
	
	// Rewards
	{
		[10*_bonus, _x] call A3A_fnc_addScorePlayer;
		[400*_bonus, _x] call A3A_fnc_addMoneyPlayer;
	} forEach (call SCRT_fnc_misc_getRebelPlayers);
	
	[10*_bonus, theBoss] call A3A_fnc_addScorePlayer;
	[200*_bonus, theBoss, true] call A3A_fnc_addMoneyPlayer;
	
	// HR boost - gang members they were going to try get off scott free
	[2*_bonus] remoteExec ["A3A_fnc_addHR", 2];
	
	// Intimidation increases police heat significantly
	[A3A_faction_riv, 20, 50] remoteExec ["A3A_fnc_addPoliceAggression", 2];
	
	["Jury Intimidated", "The jury member's car has been destroyed. Your detained members got off scott free! Police heat has increased significantly."] remoteExec ["A3A_fnc_customHint", teamPlayer];
};

// Cleanup
deleteMarker _mrkFinal;
sleep 30;
{deleteVehicle _x} forEach units _guardGrp;
deleteGroup _guardGrp;
if (!isNull _juryCar) then {deleteVehicle _juryCar};

[_taskId, "DES", 1200] spawn A3A_fnc_taskDelete;
