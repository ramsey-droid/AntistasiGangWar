#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Destroy rival gang's drug lab
params ["_markerX"];

if (!isServer and hasInterface) exitWith {};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _sideX = if (sidesX getVariable [_markerX, sideUnknown] == Occupants) then {Occupants} else {Invaders};
private _faction = Faction(_sideX);

private _limit = if (_difficultX) then {
	45 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _nameDest = [_markerX] call A3A_fnc_localizar;

private _taskId = "DES" + str A3A_taskCount;
[[teamPlayer, civilian], _taskId,
	[format [localize "STR_A3A_Missions_DES_Lab_task_desc", _nameDest, _displayTime],
	localize "STR_A3A_Missions_DES_Lab_task_header", _markerX],
	_positionX, false, 0, true, "Destroy", true
] call BIS_fnc_taskCreate;
[_taskId, "DES", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

waitUntil {sleep 1; (dateToNumber date > _dateLimitNum) || (spawner getVariable _markerX == 0)};

private _labDestroyed = false;
private _labEquipment = [];
private _guardGroups = [];

if (spawner getVariable _markerX == 0) then {
	// Find suitable building for lab
	private _houses = (nearestObjects [_positionX, ["house"], 80]) select {!((typeOf _x) in A3A_buildingBlacklist)};
	private _labBuilding = if (count _houses > 0) then {selectRandom _houses} else {objNull};
	private _labPos = if (!isNull _labBuilding) then {
		private _positions = [_labBuilding] call BIS_fnc_buildingPositions;
		if (count _positions > 0) then {selectRandom _positions} else {_positionX}
	} else {_positionX};
	
	// Spawn lab equipment (must destroy these)
	private _equipmentTypes = ["Land_ChemicalPlant_01_base_F", "Land_BarrelTrash_02_F", "Land_MetalBarrel_F"];
	private _equipmentCount = if (_difficultX) then {5} else {3};
	
	for "_i" from 0 to (_equipmentCount - 1) do {
		private _eqPos = _labPos vectorAdd [(_i - 1) * 2, 0, 0];
		private _equipment = (selectRandom _equipmentTypes) createVehicle _eqPos;
		_equipment setVariable ["A3A_labEquipment", true, true];
		_labEquipment pushBack _equipment;
	};
	
	// Add barrel traps (booby traps)
	if (_difficultX) then {
		for "_i" from 1 to 2 do {
			private _trapPos = _labPos vectorAdd [random 10 - 5, random 10 - 5, 0];
			private _trap = "APERSTripMine" createVehicle _trapPos;
		};
	};
	
	// Spawn guards
	private _guardCount = if (_difficultX) then {3} else {2};
	for "_i" from 1 to _guardCount do {
		private _guardGroup = createGroup _sideX;
		private _groupType = if (_difficultX) then {
			selectRandom ([_faction, "groupsTierMedium"] call SCRT_fnc_unit_flattenTier)
		} else {
			selectRandom ([_faction, "groupsTierSmall"] call SCRT_fnc_unit_flattenTier)
		};
		
		private _guards = [_positionX, _sideX, _groupType] call A3A_fnc_spawnGroup;
		{[_x, ""] call A3A_fnc_NATOinit; _x allowFleeing 0} forEach units _guards;
		
		[_guards, "Patrol_Area", 25, 50, 100, false, [], true] call A3A_fnc_patrolLoop;
		_guardGroups pushBack _guards;
		sleep 0.5;
	};
	
	// Monitor equipment destruction
	waitUntil {
		sleep 1;
		private _destroyedCount = 0;
		{
			if (!alive _x || {damage _x > 0.8}) then {_destroyedCount = _destroyedCount + 1};
		} forEach _labEquipment;
		
		(dateToNumber date > _dateLimitNum) ||
		(_destroyedCount >= count _labEquipment)
	};
	
	private _destroyedCount = 0;
	{
		if (!alive _x || {damage _x > 0.8}) then {_destroyedCount = _destroyedCount + 1};
	} forEach _labEquipment;
	
	if (_destroyedCount >= count _labEquipment) then {
		// Lab destroyed - create explosion
		_labDestroyed = true;
		
		[[localize "STR_A3A_Missions_DES_Lab_explosion_header", localize "STR_A3A_Missions_DES_Lab_explosion_text"], "orange"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		
		sleep 2;
		
		// Chemical explosion
		private _explosion = "HelicopterExploSmall" createVehicle _labPos;
		sleep 0.5;
		private _smoke = "SmokeShellYellow" createVehicle _labPos;
		
		// Explosion attracts police
		[A3A_faction_riv, 20, 60] remoteExec ["A3A_fnc_addAggression", 2];
		
		// Spawn police response
		private _policeGroup = createGroup A3A_faction_riv;
		private _policeType = if (_difficultX) then {
			selectRandom ([Faction(A3A_faction_riv) get "groupsSWATFireteam"] call SCRT_fnc_unit_flattenTier)
		} else {
			Faction(A3A_faction_riv) get "groupPolice"
		};
		
		private _spawnPos = [_positionX, 250, 400, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
		private _police = [_spawnPos, A3A_faction_riv, _policeType] call A3A_fnc_spawnGroup;
		{[_x, ""] call A3A_fnc_NATOinit} forEach units _police;
		_police move _labPos;
		_guardGroups pushBack _police;
		
		// Success
		[_taskId, "DES", "SUCCEEDED"] call A3A_fnc_taskSetState;
		
		// Rewards
		private _bonus = if (_difficultX) then {2} else {1};
		
		if (_difficultX) then {
			{
				[35 * _bonus, _x] call A3A_fnc_addScorePlayer;
				[1000, _x] call A3A_fnc_addMoneyPlayer;
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[12 * _bonus, theBoss] call A3A_fnc_addScorePlayer;
			[500, theBoss, true] call A3A_fnc_addMoneyPlayer;
		} else {
			{
				[20 * _bonus, _x] call A3A_fnc_addScorePlayer;
				[600, _x] call A3A_fnc_addMoneyPlayer;
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[7 * _bonus, theBoss] call A3A_fnc_addScorePlayer;
			[300, theBoss, true] call A3A_fnc_addMoneyPlayer;
		};
		
		// Civilian support impact
		[0, 5 * _bonus, _positionX] remoteExec ["A3A_fnc_citySupportChange", 2];
	};
};

if (!_labDestroyed) then {
	[_taskId, "DES", "FAILED"] call A3A_fnc_taskSetState;
	private _bonus = if (_difficultX) then {2} else {1};
	[-15 * _bonus, theBoss] call A3A_fnc_addScorePlayer;
	[5 * _bonus, 0, _positionX] remoteExec ["A3A_fnc_citySupportChange", 2];
};

sleep 30;
{deleteVehicle _x} forEach _labEquipment;
{
	{deleteVehicle _x} forEach units _x;
	deleteGroup _x;
} forEach _guardGroups;

[_taskId, "DES", 1200] spawn A3A_fnc_taskDelete;
