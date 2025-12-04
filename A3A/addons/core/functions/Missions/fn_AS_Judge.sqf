#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Intimidate or assassinate a judge handling gang prosecutions
params ["_markerX"];

if (!isServer and hasInterface) exitWith{};

private _difficultX = if (random 10 < tierWar) then {true} else {false};
private _leave = false;
private _contactX = objNull;
private _groupContact = grpNull;
private _tsk = "";
private _sideX = A3A_faction_riv; // Always police protection
private _faction = Faction(_sideX);
private _positionX = getMarkerPos _markerX;

private _limit = if (_difficultX) then {
	30 call SCRT_fnc_misc_getTimeLimit
} else {
	60 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

_nameDest = [_markerX] call A3A_fnc_localizar;
private _taskString = format [
	localize "STR_A3A_Missions_AS_Judge_task_desc",
	_nameDest,
	_displayTime
];

private _taskId = "AS" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[_taskString,localize "STR_A3A_Missions_AS_Judge_task_header",_markerX],_positionX,false,0,true,"Heal",true] call BIS_fnc_taskCreate;
[_taskId, "AS", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

private _grp = createGroup _sideX;

// Spawn judge - civilian class
private _judgeClass = selectRandom (A3A_faction_civ get "unitCivilian");
private _judge = [_grp, _judgeClass, _positionX, [], 0, "NONE"] call A3A_fnc_createUnit;
_judge setVariable ["A3A_isJudge", true, true];
_judge setVariable ["acex_headless_blacklist", true, true];

// Add kidnap action to judge
private _kidnapAction = [
	"KidnapJudge",
	localize "STR_A3A_Missions_AS_Judge_action_kidnap",
	"",
	{
		params ["_target", "_caller", "_actionId"];
		_target setVariable ["A3A_isKidnapped", true, true];
		_target setCaptive true;
		_target disableAI "MOVE";
		_target disableAI "TARGET";
		_target disableAI "AUTOTARGET";
		[[localize "STR_A3A_Missions_AS_Judge_kidnapped_header", localize "STR_A3A_Missions_AS_Judge_kidnapped_text"], "green"] remoteExecCall ["A3A_fnc_customHint", _caller];
	},
	{
		params ["_target", "_caller", "_actionId"];
		alive _target && {!(captive _target)} && {!(_target getVariable ["A3A_isKidnapped", false])}
	}
] call ace_interact_menu_fnc_createAction;
[_judge, 0, ["ACE_MainActions"], _kidnapAction] call ace_interact_menu_fnc_addActionToObject;

// Spawn bodyguards - police/SWAT
private _bodyguardCount = if (_difficultX) then {6} else {3};
private _bodyguardClass = if (_difficultX) then {
	// SWAT protection for difficult
	selectRandom ([Faction(A3A_faction_riv) get "groupsSWATFireteam"] call SCRT_fnc_unit_flattenTier)
} else {
	// Regular police
	Faction(A3A_faction_riv) get "unitPolice"
};

for "_i" from 1 to _bodyguardCount do {
	private _guard = [_grp, _bodyguardClass, _positionX, [], 0, "NONE"] call A3A_fnc_createUnit;
	[_guard, ""] call A3A_fnc_NATOinit;
	_guard allowFleeing 0;
};

_grp selectLeader _judge;
sleep 1;

// Patrol around courthouse
[_grp, "Patrol_Area", 25, 50, 100, false, [], true] call A3A_fnc_patrolLoop;

private _kidnapped = false;
private _released = false;

waitUntil {
	sleep 1; 
	if (alive _judge && {_judge getVariable ["A3A_isKidnapped", false]}) then {
		_kidnapped = true;
		// Give player time to release or kill
		private _kidnappedTime = time;
		waitUntil {
			sleep 1;
			(!alive _judge) || 
			(time - _kidnappedTime > 300) || // 5 minutes to decide
			(dateToNumber date > _dateLimitNum)
		};
		if (alive _judge && {time - _kidnappedTime > 300}) then {
			// Released after intimidation
			_released = true;
			_judge setCaptive false;
			_judge enableAI "MOVE";
			_judge enableAI "TARGET";
			_judge enableAI "AUTOTARGET";
		};
	};
	(dateToNumber date > _dateLimitNum) || (!alive _judge) || _released
};

if (!alive _judge) then {
	// Killed the judge
	[_taskId, "AS", "SUCCEEDED"] call A3A_fnc_taskSetState;
	
	// High police aggression for assassination
	[A3A_faction_riv, 30, 90] remoteExec ["A3A_fnc_addAggression", 2];
	
	if (_difficultX) then {
		{
			[50, _x] call A3A_fnc_addScorePlayer;
			[900, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[15, theBoss] call A3A_fnc_addScorePlayer;
		[500, theBoss, true] call A3A_fnc_addMoneyPlayer;
		[_markerX, 60] call A3A_fnc_addTimeForIdle;
	} else {
		{
			[30, _x] call A3A_fnc_addScorePlayer;
			[600, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[10, theBoss] call A3A_fnc_addScorePlayer;
		[300, theBoss, true] call A3A_fnc_addMoneyPlayer;
		[_markerX, 30] call A3A_fnc_addTimeForIdle;
	};
} else {
	if (_released) then {
		// Successfully intimidated
		[_taskId, "AS", "SUCCEEDED"] call A3A_fnc_taskSetState;
		
		// Lower police aggression for non-lethal approach
		[A3A_faction_riv, 10, 30] remoteExec ["A3A_fnc_addAggression", 2];
		
		if (_difficultX) then {
			{
				[35, _x] call A3A_fnc_addScorePlayer;
				[700, _x] call A3A_fnc_addMoneyPlayer;
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[10, theBoss] call A3A_fnc_addScorePlayer;
			[400, theBoss, true] call A3A_fnc_addMoneyPlayer;
			[_markerX, 45] call A3A_fnc_addTimeForIdle;
		} else {
			{
				[20, _x] call A3A_fnc_addScorePlayer;
				[450, _x] call A3A_fnc_addMoneyPlayer;
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[7, theBoss] call A3A_fnc_addScorePlayer;
			[250, theBoss, true] call A3A_fnc_addMoneyPlayer;
			[_markerX, 25] call A3A_fnc_addTimeForIdle;
		};
	} else {
		// Failed mission
		[_taskId, "AS", "FAILED"] call A3A_fnc_taskSetState;
		if (_difficultX) then {
			[-50, theBoss] call A3A_fnc_addScorePlayer;
			[_markerX, -60] call A3A_fnc_addTimeForIdle;
		} else {
			[-25, theBoss] call A3A_fnc_addScorePlayer;
			[_markerX, -30] call A3A_fnc_addTimeForIdle;
		};
	};
};

sleep 30;

{deleteVehicle _x} forEach units _grp;
deleteGroup _grp;

[_taskId, "AS", 1200] spawn A3A_fnc_taskDelete;
