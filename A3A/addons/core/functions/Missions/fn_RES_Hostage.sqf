#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Rescue the boss's family member from rival gang kidnappers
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

private _taskId = "RES" + str A3A_taskCount;
[[teamPlayer, civilian], _taskId,
	[format [localize "STR_A3A_Missions_RES_Hostage_task_desc", _nameDest, _displayTime],
	localize "STR_A3A_Missions_RES_Hostage_task_header", _markerX],
	_positionX, false, 0, true, "run", true
] call BIS_fnc_taskCreate;
[_taskId, "RES", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

// Find a house for the hostage
private _houses = (nearestObjects [_positionX, ["house"], 80]) select {!((typeOf _x) in A3A_buildingBlacklist)};
private _houseX = if (count _houses > 0) then {selectRandom _houses} else {objNull};
private _hostagePos = if (!isNull _houseX) then {
	private _positions = [_houseX] call BIS_fnc_buildingPositions;
	if (count _positions > 0) then {selectRandom _positions} else {_positionX}
} else {_positionX};

// Create hostage
private _hostageGroup = createGroup civilian;
private _hostageClass = selectRandom (A3A_faction_civ get "unitCivilian");
private _hostage = [_hostageGroup, _hostageClass, _hostagePos, [], 0, "NONE"] call A3A_fnc_createUnit;
_hostage setVariable ["A3A_bossFamily", true, true];
_hostage setVariable ["acex_headless_blacklist", true, true];
_hostage setCaptive true;
_hostage disableAI "MOVE";
_hostage setUnitPos "DOWN";
removeAllWeapons _hostage;

// Apply gang customization
private _gangOrigin = missionNamespace getVariable ["A3A_gangOrigin", "street"];
private _gangFaces = (A3A_gangOriginsData getOrDefault [_gangOrigin, createHashMap]) getOrDefault ["faces", A3A_faction_reb get "faces"];
private _gangVoices = (A3A_gangOriginsData getOrDefault [_gangOrigin, createHashMap]) getOrDefault ["voices", A3A_faction_reb get "voices"];

if (count _gangFaces > 0) then {
	_hostage setFace (selectRandom _gangFaces);
};
if (count _gangVoices > 0) then {
	private _voice = selectRandom _gangVoices;
	[_hostage, _voice select 0] remoteExec ["setSpeaker"];
};

// Spawn guards - rival gang members
private _guardGroups = [];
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
	
	[_guards, "Patrol_Area", 20, 40, 80, false, [], true] call A3A_fnc_patrolLoop;
	_guardGroups pushBack _guards;
	sleep 0.5;
};

// Add free action to hostage
private _freeAction = [
	"FreeHostage",
	localize "STR_A3A_Missions_RES_Hostage_action_free",
	"",
	{
		params ["_target", "_caller", "_actionId"];
		_target setVariable ["A3A_isFreed", true, true];
		_target setCaptive false;
		_target enableAI "MOVE";
		_target setUnitPos "AUTO";
		[_target] join (group _caller);
		[[localize "STR_A3A_Missions_RES_Hostage_freed_header", localize "STR_A3A_Missions_RES_Hostage_freed_text"], "green"] remoteExecCall ["A3A_fnc_customHint", _caller];
	},
	{
		params ["_target", "_caller", "_actionId"];
		alive _target && {captive _target} && {!(_target getVariable ["A3A_isFreed", false])}
	}
] call ace_interact_menu_fnc_createAction;
[_hostage, 0, ["ACE_MainActions"], _freeAction] call ace_interact_menu_fnc_addActionToObject;

// Alarm system - if guards see players
private _alarmTriggered = false;
[_guardGroups, _hostage, _sideX, _positionX, _difficultX] spawn {
	params ["_groups", "_hostage", "_side", "_pos", "_difficult"];
	
	waitUntil {
		sleep 2;
		private _detected = false;
		{
			private _grp = _x;
			{
				if (leader _grp knowsAbout _x > 2) exitWith {_detected = true};
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			if (_detected) exitWith {};
		} forEach _groups;
		
		(!alive _hostage) || (_hostage getVariable ["A3A_isFreed", false]) || _detected
	};
	
	if (alive _hostage && {!(_hostage getVariable ["A3A_isFreed", false])}) then {
		// Alarm! Spawn reinforcements
		[[localize "STR_A3A_Missions_RES_Hostage_alarm_header", localize "STR_A3A_Missions_RES_Hostage_alarm_text"], "red"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		
		sleep (if (_difficult) then {180} else {300}); // 3-5 minutes
		
		if (alive _hostage) then {
			// Reinforcements arrive
			private _reinforcementGroup = createGroup _side;
			private _groupType = if (_difficult) then {
				selectRandom ([Faction(_side), "groupsTierSquads"] call SCRT_fnc_unit_flattenTier)
			} else {
				selectRandom ([Faction(_side), "groupsTierMedium"] call SCRT_fnc_unit_flattenTier)
			};
			
			private _spawnPos = [_pos, 200, 300, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
			private _reinforcements = [_spawnPos, _side, _groupType] call A3A_fnc_spawnGroup;
			{[_x, ""] call A3A_fnc_NATOinit} forEach units _reinforcements;
			_reinforcements move _pos;
			
			[[localize "STR_A3A_Missions_RES_Hostage_reinforcements_header", localize "STR_A3A_Missions_RES_Hostage_reinforcements_text"], "red"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		};
	};
};

// Get HQ position for return
private _hqPos = getMarkerPos respawnTeamPlayer;

waitUntil {
	sleep 1;
	(dateToNumber date > _dateLimitNum) ||
	(!alive _hostage) ||
	(_hostage getVariable ["A3A_isFreed", false] && {_hostage distance _hqPos < 50})
};

if (alive _hostage && {_hostage getVariable ["A3A_isFreed", false]} && {_hostage distance _hqPos < 50}) then {
	// Success - rescued and returned
	[_taskId, "RES", "SUCCEEDED"] call A3A_fnc_taskSetState;
	
	[[localize "STR_A3A_Missions_RES_Hostage_success_header", localize "STR_A3A_Missions_RES_Hostage_success_text"], "green"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
	
	// High rewards for family rescue
	if (_difficultX) then {
		{
			[60, _x] call A3A_fnc_addScorePlayer;
			[1200, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[20, theBoss] call A3A_fnc_addScorePlayer;
		[600, theBoss, true] call A3A_fnc_addMoneyPlayer;
		[_markerX, 60] call A3A_fnc_addTimeForIdle;
	} else {
		{
			[40, _x] call A3A_fnc_addScorePlayer;
			[800, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[15, theBoss] call A3A_fnc_addScorePlayer;
		[400, theBoss, true] call A3A_fnc_addMoneyPlayer;
		[_markerX, 40] call A3A_fnc_addTimeForIdle;
	};
	
	sleep 5;
	deleteVehicle _hostage;
} else {
	if (!alive _hostage) then {
		// Failed - hostage died (major penalty)
		[_taskId, "RES", "FAILED"] call A3A_fnc_taskSetState;
		
		[[localize "STR_A3A_Missions_RES_Hostage_dead_header", localize "STR_A3A_Missions_RES_Hostage_dead_text"], "red"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
		
		if (_difficultX) then {
			[-80, theBoss] call A3A_fnc_addScorePlayer;
			[_markerX, -90] call A3A_fnc_addTimeForIdle;
		} else {
			[-50, theBoss] call A3A_fnc_addScorePlayer;
			[_markerX, -60] call A3A_fnc_addTimeForIdle;
		};
	} else {
		// Failed - time ran out
		[_taskId, "RES", "FAILED"] call A3A_fnc_taskSetState;
		if (_difficultX) then {
			[-40, theBoss] call A3A_fnc_addScorePlayer;
			[_markerX, -60] call A3A_fnc_addTimeForIdle;
		} else {
			[-25, theBoss] call A3A_fnc_addScorePlayer;
			[_markerX, -40] call A3A_fnc_addTimeForIdle;
		};
	};
};

sleep 30;
{
	{deleteVehicle _x} forEach units _x;
	deleteGroup _x;
} forEach _guardGroups;
deleteGroup _hostageGroup;

[_taskId, "RES", 1200] spawn A3A_fnc_taskDelete;
