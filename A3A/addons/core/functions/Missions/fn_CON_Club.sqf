#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Take over a nightclub for passive income
params ["_markerX"];

if (!isServer and hasInterface) exitWith {};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _sideX = if (sidesX getVariable [_markerX, sideUnknown] == Occupants) then {Occupants} else {Invaders};
private _faction = Faction(_sideX);

private _limit = if (_difficultX) then {
	60 call SCRT_fnc_misc_getTimeLimit
} else {
	120 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _nameDest = [_markerX] call A3A_fnc_localizar;

private _taskId = "CON" + str A3A_taskCount;
[[teamPlayer, civilian], _taskId,
	[format [localize "STR_A3A_Missions_CON_Club_task_desc", _nameDest, _displayTime],
	localize "STR_A3A_Missions_CON_Club_task_header", _markerX],
	_positionX, false, 0, true, "Target", true
] call BIS_fnc_taskCreate;
[_taskId, "CON", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

// Find suitable building for nightclub
private _buildings = nearestObjects [_positionX, ["house"], 100];
private _clubBuilding = if (count _buildings > 0) then {
	// Try to find a larger building
	private _largeBulidings = _buildings select {
		count ([_x] call BIS_fnc_buildingPositions) > 8 &&
		!((typeOf _x) in A3A_buildingBlacklist)
	};
	if (count _largeBulidings > 0) then {selectRandom _largeBulidings} else {selectRandom _buildings}
} else {objNull};

private _clubPos = if (!isNull _clubBuilding) then {getPosATL _clubBuilding} else {_positionX};

// Create control marker
private _controlMarker = createMarker [format ["CON_Club_%1", random 100], _clubPos];
_controlMarker setMarkerShape "ELLIPSE";
_controlMarker setMarkerSize [50, 50];
_controlMarker setMarkerColor "ColorRed";
_controlMarker setMarkerBrush "Border";
_controlMarker setMarkerAlpha 0.5;

// Spawn rival gang defenders
private _defenderGroups = [];
private _groupCount = if (_difficultX) then {3} else {2};

for "_i" from 1 to _groupCount do {
	private _defenderGroup = createGroup _sideX;
	private _groupType = if (_difficultX) then {
		selectRandom ([_faction, "groupsTierMedium"] call SCRT_fnc_unit_flattenTier)
	} else {
		selectRandom ([_faction, "groupsTierSmall"] call SCRT_fnc_unit_flattenTier)
	};
	
	private _defenders = [_clubPos, _sideX, _groupType] call A3A_fnc_spawnGroup;
	{[_x, ""] call A3A_fnc_NATOinit; _x allowFleeing 0} forEach units _defenders;
	
	[_defenders, "Patrol_Area", 30, 50, 80, false, [], true] call A3A_fnc_patrolLoop;
	_defenderGroups pushBack _defenders;
	sleep 0.5;
};

// Add some civilian partygoers inside
private _civilians = [];
if (!isNull _clubBuilding) then {
	private _positions = [_clubBuilding] call BIS_fnc_buildingPositions;
	private _civCount = (count _positions) min 5;
	
	for "_i" from 1 to _civCount do {
		private _civGroup = createGroup civilian;
		private _civClass = selectRandom (A3A_faction_civ get "unitCivilian");
		private _civ = [_civGroup, _civClass, selectRandom _positions, [], 0, "NONE"] call A3A_fnc_createUnit;
		_civ setVariable ["acex_headless_blacklist", true, true];
		_civ setBehaviour "CARELESS";
		_civ disableAI "MOVE";
		_civilians pushBack _civ;
	};
};

// Wait for players to clear area
private _holdTime = if (_difficultX) then {180} else {120}; // 2-3 minutes hold time
private _areaCleared = false;
private _holdStartTime = 0;

waitUntil {
	sleep 2;
	
	// Check if any rival gang members alive in area
	private _enemiesInArea = 0;
	{
		{
			if (alive _x && {_x distance _clubPos < 60}) then {_enemiesInArea = _enemiesInArea + 1};
		} forEach units _x;
	} forEach _defenderGroups;
	
	// Check if players in area
	private _playersInArea = {_x distance _clubPos < 60} count (call SCRT_fnc_misc_getRebelPlayers);
	
	if (_enemiesInArea == 0 && _playersInArea > 0) then {
		if (!_areaCleared) then {
			_areaCleared = true;
			_holdStartTime = time;
			[[localize "STR_A3A_Missions_CON_Club_hold_header", format [localize "STR_A3A_Missions_CON_Club_hold_text", _holdTime]], "green"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		};
	} else {
		if (_areaCleared) then {
			_areaCleared = false;
			[[localize "STR_A3A_Missions_CON_Club_contested_header", localize "STR_A3A_Missions_CON_Club_contested_text"], "orange"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		};
	};
	
	(dateToNumber date > _dateLimitNum) ||
	(_areaCleared && {time - _holdStartTime >= _holdTime})
};

// Spawn counterattack during hold
if (_areaCleared && {time - _holdStartTime < _holdTime}) then {
	[_clubPos, _sideX, _difficultX, _defenderGroups] spawn {
		params ["_pos", "_side", "_difficult", "_groups"];
		
		sleep (if (_difficult) then {60} else {90}); // 1-1.5 minutes into hold
		
		[[localize "STR_A3A_Missions_CON_Club_counterattack_header", localize "STR_A3A_Missions_CON_Club_counterattack_text"], "red"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		
		// Spawn counterattack force
		private _counterGroup = createGroup _side;
		private _groupType = if (_difficult) then {
			selectRandom ([Faction(_side), "groupsTierSquads"] call SCRT_fnc_unit_flattenTier)
		} else {
			selectRandom ([Faction(_side), "groupsTierMedium"] call SCRT_fnc_unit_flattenTier)
		};
		
		private _spawnPos = [_pos, 150, 250, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
		private _attackers = [_spawnPos, _side, _groupType] call A3A_fnc_spawnGroup;
		{[_x, ""] call A3A_fnc_NATOinit} forEach units _attackers;
		_attackers move _pos;
		_groups pushBack _attackers;
	};
};

if (_areaCleared && {time - _holdStartTime >= _holdTime}) then {
	// Success - club captured
	[_taskId, "CON", "SUCCEEDED"] call A3A_fnc_taskSetState;
	
	[[localize "STR_A3A_Missions_CON_Club_success_header", localize "STR_A3A_Missions_CON_Club_success_text"], "green"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
	
	// High rewards + territory benefits
	if (_difficultX) then {
		{
			[40, _x] call A3A_fnc_addScorePlayer;
			[1000, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[15, theBoss] call A3A_fnc_addScorePlayer;
		[500, theBoss, true] call A3A_fnc_addMoneyPlayer;
		[_markerX, 60] call A3A_fnc_addTimeForIdle;
	} else {
		{
			[25, _x] call A3A_fnc_addScorePlayer;
			[700, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[10, theBoss] call A3A_fnc_addScorePlayer;
		[350, theBoss, true] call A3A_fnc_addMoneyPlayer;
		[_markerX, 40] call A3A_fnc_addTimeForIdle;
	};
	
	// Civilian support boost (people like the new management)
	[0, 10, _clubPos] remoteExec ["A3A_fnc_citySupportChange", 2];
	
	// TODO: Could add passive income mechanic here
	// _clubBuilding setVariable ["A3A_clubOwned", true, true];
	// Add to income generation system
	
} else {
	// Failed
	[_taskId, "CON", "FAILED"] call A3A_fnc_taskSetState;
	if (_difficultX) then {
		[-30, theBoss] call A3A_fnc_addScorePlayer;
		[_markerX, -60] call A3A_fnc_addTimeForIdle;
	} else {
		[-20, theBoss] call A3A_fnc_addScorePlayer;
		[_markerX, -40] call A3A_fnc_addTimeForIdle;
	};
};

sleep 30;
{deleteVehicle _x} forEach _civilians;
{
	{deleteVehicle _x} forEach units _x;
	deleteGroup _x;
} forEach _defenderGroups;
deleteMarker _controlMarker;

[_taskId, "CON", 1200] spawn A3A_fnc_taskDelete;
