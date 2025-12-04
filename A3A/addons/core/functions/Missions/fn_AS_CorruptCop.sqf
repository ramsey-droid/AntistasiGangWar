#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Expose or eliminate a corrupt cop working with a rival gang
params ["_markerX"];

if (!isServer and hasInterface) exitWith{};

private _difficultX = if (random 10 < tierWar) then {true} else {false};
private _leave = false;
private _contactX = objNull;
private _groupContact = grpNull;
private _tsk = "";
private _positionX = getMarkerPos _markerX;

// Corrupt cop is working with whichever gang controls this city
private _gangSide = sidesX getVariable [_markerX, Occupants];
private _faction = Faction(_gangSide);

private _limit = if (_difficultX) then {
	30 call SCRT_fnc_misc_getTimeLimit
} else {
	60 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

_nameDest = [_markerX] call A3A_fnc_localizar;
private _taskString = format [
	"A corrupt police officer in %1 has been taking bribes from the local gang. Either eliminate the officer or steal evidence from their patrol car to get them arrested. Stealing the evidence without killing them will decrease police heat. Time limit: %2",
	_nameDest,
	_displayTime
];

private _taskId = "AS" + str A3A_taskCount;
[[teamPlayer,civilian],_taskId,[_taskString,"Corrupt Cop",_markerX],_positionX,false,0,true,"Heal",true] call BIS_fnc_taskCreate;
[_taskId, "AS", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

private _grp = createGroup Rivals; // Police side

// Spawn corrupt cop - use police officer from Rivals faction
private _copClass = selectRandom (A3A_faction_riv get "unitPolice");
private _corruptCop = [_grp, _copClass, _positionX, [], 0, "NONE"] call A3A_fnc_createUnit;
_corruptCop setVariable ["A3A_isCorruptCop", true, true];
_corruptCop setVariable ["acex_headless_blacklist", true, true];

// Spawn police patrol car
private _vehType = selectRandom (A3A_faction_riv get "vehiclesRivalsCars");
private _spawnPos = [_positionX, 20, 50, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
private _vehicleData = [_spawnPos, 0, _vehType, Rivals] call A3A_fnc_RivalsSpawnVehicle;
private _policeVehicle = _vehicleData select 0;
_policeVehicle setVariable ["A3A_policeEvidence", true, true];
_policeVehicle lock 2; // Lock the vehicle

// Move cop to vehicle as driver
_corruptCop assignAsDriver _policeVehicle;
_corruptCop moveInDriver _policeVehicle;

// Add action to steal evidence from vehicle
private _stealAction = [
	"StealEvidence",
	"<t color='#00FF00'>Steal Corruption Evidence</t>",
	"",
	{
		params ["_target", "_caller", "_actionId"];
		
		// Check if cop is still alive
		private _copAlive = {alive _x && {_x getVariable ["A3A_isCorruptCop", false]}} count allUnits > 0;
		
		if (!_copAlive) then {
			["Evidence Failed", "The cop is dead - there's no one to arrest! The evidence is useless now."] remoteExec ["A3A_fnc_customHint", _caller];
		} else {
			_target setVariable ["A3A_evidenceStolen", true, true];
			_target removeAction _actionId;
			["Evidence Stolen", "Corruption evidence obtained! Get it back to HQ and we'll forward it to some Journalists."] remoteExec ["A3A_fnc_customHint", _caller];
		};
	},
	{
		params ["_target", "_caller"];
		!(_target getVariable ["A3A_evidenceStolen", false]) && 
		{_caller distance _target < 5} &&
		{side _caller == teamPlayer}
	}
] remoteExec ["addAction", [0, -2] select isDedicated, _policeVehicle];

// Spawn backup police (lower difficulty = fewer backup)
private _backupCount = if (_difficultX) then {2} else {1};
for "_i" from 1 to _backupCount do {
	private _backupClass = selectRandom (A3A_faction_riv get "unitPolice");
	private _backupCop = [_grp, _backupClass, _positionX, [], 0, "FORM"] call A3A_fnc_createUnit;
	_backupCop assignAsGunner _policeVehicle;
	_backupCop moveInAny _policeVehicle;
};

// Police patrol route
[_grp, "Patrol_Area", 50, 200, 300, true, _positionX, false] call A3A_fnc_patrolLoop;

private _base = petros;
private _evidenceStolen = false;
private _copKilled = false;

// Mission success flags
private _success = false;
private _killedMethod = false;

waitUntil {
	sleep 5;
	
	// Check if cop was killed
	if (!alive _corruptCop) then {
		_copKilled = true;
	};
	
	// Check if evidence was stolen
	if (_policeVehicle getVariable ["A3A_evidenceStolen", false]) then {
		_evidenceStolen = true;
	};
	
	// Win condition 1: Kill the corrupt cop (quick but increases heat)
	if (_copKilled && !_evidenceStolen && !_success) exitWith {
		_success = true;
		_killedMethod = true;
		true
	};
	
	// Win condition 2: Steal evidence and return to HQ (cop must be alive)
	if (_evidenceStolen && alive _corruptCop && !_success) then {
		private _nearHQ = allPlayers select {
			_x distance _base < 50 && 
			{side _x == teamPlayer}
		};
		
		if (count _nearHQ > 0) exitWith {
			_success = true;
			true
		};
	};
	
	// Fail condition: Time limit expired
	if (dateToNumber date > _dateLimitNum) exitWith {
		_leave = true;
		true
	};
	
	false
};

// Handle mission outcome
if (_success) then {
	if (_killedMethod) then {
		// Killed the cop - increases heat
		[5, theBoss] call A3A_fnc_addScorePlayer;
		[500, theBoss] call A3A_fnc_addMoneyPlayer;
		{
			[2, _x] call A3A_fnc_addScorePlayer;
			[200, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		
		// Increase police heat for killing a cop
		[A3A_faction_riv, 15, 45] remoteExec ["A3A_fnc_addPoliceAggression", 2];
		
		["Corrupt Cop Eliminated", "The corrupt cop has been eliminated, but killing a police officer has increased heat!"] remoteExec ["A3A_fnc_customHint", teamPlayer];
		[_taskId, "AS", "SUCCEEDED"] call A3A_fnc_taskUpdate;
	} else {
		// Exposed the cop - they get arrested, decreases heat
		[10, theBoss] call A3A_fnc_addScorePlayer;
		[800, theBoss] call A3A_fnc_addMoneyPlayer;
		{
			[5, _x] call A3A_fnc_addScorePlayer;
			[400, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		
		// Decrease police heat for helping clean up corruption
		[A3A_faction_riv, -20, -30] remoteExec ["A3A_fnc_addPoliceAggression", 2];
		
		["Corrupt Cop Arrested", "The evidence got the corrupt cop arrested! Police heat decreased."] remoteExec ["A3A_fnc_customHint", teamPlayer];
		[_taskId, "AS", "SUCCEEDED"] call A3A_fnc_taskUpdate;
	};
} else {
	["Mission Failed", "Time ran out before you could deal with the corrupt cop."] remoteExec ["A3A_fnc_customHint", teamPlayer];
	[_taskId, "AS", "FAILED"] call A3A_fnc_taskUpdate;
	{
		[-2, _x] call A3A_fnc_addScorePlayer;
	} forEach (call SCRT_fnc_misc_getRebelPlayers);
};

// Cleanup
sleep 30;
{deleteVehicle _x} forEach units _grp;
deleteGroup _grp;
if (!isNull _policeVehicle) then {deleteVehicle _policeVehicle};

[_taskId, "AS", 1200] spawn A3A_fnc_taskDelete;
