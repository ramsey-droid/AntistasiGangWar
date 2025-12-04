#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Collect dirty money from multiple stash houses and launder it
params ["_markerX"];

if (!isServer and hasInterface) exitWith {};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _posbase = getMarkerPos respawnTeamPlayer;

private _limit = if (_difficultX) then {
	60 call SCRT_fnc_misc_getTimeLimit
} else {
	120 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

// Find stash house locations (enemy territory towns)
private _stashHouses = citiesX select {
	private _side = sidesX getVariable [_x, sideUnknown];
	(_side in [Occupants, Invaders]) &&
	{_x distance _positionX < 3000} &&
	{_x distance _positionX > 500}
};

if (count _stashHouses < 2) exitWith {
	["LOG"] remoteExec ["A3A_fnc_missionRequest", 2];
	Error("Not enough stash house locations, requesting new LOG mission.");
};

// Select 2-3 stash houses
private _stashCount = if (_difficultX) then {3} else {2};
private _selectedStashes = [];
for "_i" from 1 to ((_stashCount min (count _stashHouses))) do {
	private _stash = selectRandom _stashHouses;
	_selectedStashes pushBack _stash;
	_stashHouses deleteAt (_stashHouses find _stash);
};

// Find laundry location (our territory)
private _laundryLocations = (resourcesX + factories + citiesX) select {
	sidesX getVariable [_x, sideUnknown] == teamPlayer &&
	{_x distance _positionX > 800}
};

if (count _laundryLocations == 0) exitWith {
	["LOG"] remoteExec ["A3A_fnc_missionRequest", 2];
	Error("No valid laundry location found, requesting new LOG mission.");
};

private _laundryMarker = selectRandom _laundryLocations;
private _laundryPos = getMarkerPos _laundryMarker;
private _laundryName = [_laundryMarker] call A3A_fnc_localizar;

// Create vehicle for transport
private _vehicleClass = selectRandom (A3A_faction_civ get "vehiclesCivCar");
private _pos = _posbase findEmptyPosition [5, 50, _vehicleClass];
private _transportVeh = _vehicleClass createVehicle _pos;
[_transportVeh, teamPlayer] call A3A_fnc_AIVEHinit;
_transportVeh setVariable ["A3A_laundryVehicle", true, true];
_transportVeh setVariable ["A3A_moneyCollected", 0, true];
_transportVeh setVariable ["A3A_laundryDestination", _laundryPos, true];

{_x reveal _transportVeh} forEach (allPlayers - entities "HeadlessClient_F");

// Create markers for stash houses
private _stashMarkers = [];
{
	private _stashPos = getMarkerPos _x;
	private _stashName = [_x] call A3A_fnc_localizar;
	private _mrk = createMarker [format ["LOG_Launder_Stash_%1", _forEachIndex], _stashPos];
	_mrk setMarkerShape "ICON";
	_mrk setMarkerType "loc_bunker";
	_mrk setMarkerText format [localize "STR_A3A_Missions_LOG_Launder_marker_stash", _forEachIndex + 1];
	_mrk setMarkerColor "ColorRed";
	_stashMarkers pushBack _mrk;
} forEach _selectedStashes;

// Create marker for laundry
private _mrkLaundry = createMarker [format ["LOG_Launder_Dest_%1", random 100], _laundryPos];
_mrkLaundry setMarkerShape "ICON";
_mrkLaundry setMarkerType "loc_Bunker";
_mrkLaundry setMarkerText localize "STR_A3A_Missions_LOG_Launder_marker_laundry";
_mrkLaundry setMarkerColor "ColorGreen";

// Create task
private _taskId = "LOG" + str A3A_taskCount;
[[teamPlayer, civilian], _taskId,
	[format [localize "STR_A3A_Missions_LOG_Launder_task_desc", count _selectedStashes, _laundryName, _displayTime],
	localize "STR_A3A_Missions_LOG_Launder_task_header", _stashMarkers],
	_positionX, false, 0, true, "Money", true
] call BIS_fnc_taskCreate;
[_taskId, "LOG", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

[_transportVeh, localize "STR_marker_mission_vehicle"] spawn A3A_fnc_inmuneConvoy;

// Spawn money cases at stash houses
private _moneyCases = [];
{
	private _stashPos = getMarkerPos _x;
	private _housePos = _stashPos;
	
	// Find suitable house
	private _houses = (nearestObjects [_stashPos, ["house"], 80]) select {!((typeOf _x) in A3A_buildingBlacklist)};
	if (count _houses > 0) then {
		private _house = selectRandom _houses;
		private _positions = [_house] call BIS_fnc_buildingPositions;
		if (count _positions > 0) then {
			_housePos = selectRandom _positions;
		};
	};
	
	private _moneyCase = "Land_Suitcase_F" createVehicle _housePos;
	_moneyCase setVariable ["A3A_moneyAmount", 5000, true];
	_moneyCase setVariable ["A3A_stashHouse", _x, true];
	_moneyCases pushBack _moneyCase;
	
	// Add action to collect money
	private _collectAction = [
		"CollectMoney",
		localize "STR_A3A_Missions_LOG_Launder_action_collect",
		"",
		{
			params ["_target", "_caller", "_actionId"];
			private _veh = nearestObject [_caller, "LandVehicle"];
			if (!isNull _veh && {_veh getVariable ["A3A_laundryVehicle", false]} && {_veh distance _caller < 10}) then {
				private _amount = _target getVariable ["A3A_moneyAmount", 0];
				private _currentMoney = _veh getVariable ["A3A_moneyCollected", 0];
				_veh setVariable ["A3A_moneyCollected", _currentMoney + _amount, true];
				[[localize "STR_A3A_Missions_LOG_Launder_collected_header", format [localize "STR_A3A_Missions_LOG_Launder_collected_text", _amount]], "green"] remoteExecCall ["A3A_fnc_customHint", _caller];
				deleteVehicle _target;
			} else {
				[[localize "STR_A3A_Missions_LOG_Launder_novehicle_header", localize "STR_A3A_Missions_LOG_Launder_novehicle_text"], "orange"] remoteExecCall ["A3A_fnc_customHint", _caller];
			};
		},
		{
			params ["_target", "_caller", "_actionId"];
			alive _target
		}
	] call ace_interact_menu_fnc_createAction;
	[_moneyCase, 0, ["ACE_MainActions"], _collectAction] call ace_interact_menu_fnc_addActionToObject;
} forEach _selectedStashes;

// Random police checkpoints
private _checkpointActive = false;
if (random 100 < 40) then { // 40% chance
	[_transportVeh, _laundryPos, _difficultX] spawn {
		params ["_veh", "_dest", "_difficult"];
		sleep (60 + random 120); // Random delay
		
		if (alive _veh) then {
			private _vehPos = getPosATL _veh;
			private _dirToLaundry = _vehPos getDir _dest;
			private _checkpointPos = _vehPos getPos [500 + random 300, _dirToLaundry];
			
			// Spawn checkpoint
			private _checkpointGroup = createGroup A3A_faction_riv;
			private _policeClass = Faction(A3A_faction_riv) get "unitPolice";
			private _copCount = if (_difficult) then {4} else {2};
			
			for "_i" from 1 to _copCount do {
				private _cop = [_checkpointGroup, _policeClass, _checkpointPos, [], 5, "NONE"] call A3A_fnc_createUnit;
				[_cop, ""] call A3A_fnc_NATOinit;
			};
			
			[[localize "STR_A3A_Missions_LOG_Launder_checkpoint_header", localize "STR_A3A_Missions_LOG_Launder_checkpoint_text"], "orange"] remoteExecCall ["A3A_fnc_customHint", crew _veh];
		};
	};
};

waitUntil {
	sleep 1;
	(dateToNumber date > _dateLimitNum) ||
	(!alive _transportVeh) ||
	(_transportVeh distance _laundryPos < 30 && {_transportVeh getVariable ["A3A_moneyCollected", 0] > 0})
};

if (alive _transportVeh && {_transportVeh distance _laundryPos < 30}) then {
	private _moneyAmount = _transportVeh getVariable ["A3A_moneyCollected", 0];
	private _maxMoney = count _selectedStashes * 5000;
	
	if (_moneyAmount > 0) then {
		[_taskId, "LOG", "SUCCEEDED"] call A3A_fnc_taskSetState;
		
		// Calculate completion bonus
		private _completionRatio = _moneyAmount / _maxMoney;
		private _baseReward = if (_difficultX) then {1000} else {600};
		private _reward = round (_baseReward * _completionRatio);
		
		{
			[round (30 * _completionRatio), _x] call A3A_fnc_addScorePlayer;
			[_reward, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[round (10 * _completionRatio), theBoss] call A3A_fnc_addScorePlayer;
		[round (_reward * 0.5), theBoss, true] call A3A_fnc_addMoneyPlayer;
		
		if (_completionRatio >= 1.0) then {
			[[localize "STR_A3A_Missions_LOG_Launder_perfect_header", localize "STR_A3A_Missions_LOG_Launder_perfect_text"], "green"] remoteExecCall ["A3A_fnc_customHint", crew _transportVeh];
		};
	} else {
		[_taskId, "LOG", "FAILED"] call A3A_fnc_taskSetState;
		[-20, theBoss] call A3A_fnc_addScorePlayer;
	};
} else {
	[_taskId, "LOG", "FAILED"] call A3A_fnc_taskSetState;
	[-20, theBoss] call A3A_fnc_addScorePlayer;
};

sleep 10;
{deleteMarker _x} forEach _stashMarkers;
deleteMarker _mrkLaundry;
{deleteVehicle _x} forEach _moneyCases;
if (!isNull _transportVeh) then {deleteVehicle _transportVeh};

[_taskId, "LOG", 1200] spawn A3A_fnc_taskDelete;
