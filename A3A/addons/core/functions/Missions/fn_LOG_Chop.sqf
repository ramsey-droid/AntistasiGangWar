#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Steal a high-value vehicle and deliver to chop shop
params ["_markerX"];

if (!isServer and hasInterface) exitWith {};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _sideX = if (sidesX getVariable [_markerX,sideUnknown] == Occupants) then {Occupants} else {Invaders};
private _faction = Faction(_sideX);

private _limit = if (_difficultX) then {
	45 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

private _nameDest = [_markerX] call A3A_fnc_localizar;

// Select high-value vehicle to steal
private _vehiclePool = if (_difficultX) then {
	_faction get "vehiclesLightAPCs" + _faction get "vehiclesAPCs"
} else {
	_faction get "vehiclesTrucks" + _faction get "vehiclesCargoTrucks"
};
private _targetVehicleClass = selectRandom _vehiclePool;

// Find chop shop location (our territory)
private _chopShops = (resourcesX + factories) select {
	sidesX getVariable [_x, sideUnknown] == teamPlayer &&
	{_x distance _positionX > 800} &&
	{_x distance _positionX < 3000}
};

if (count _chopShops == 0) exitWith {
	["LOG"] remoteExec ["A3A_fnc_missionRequest", 2];
	Error("No valid chop shop location found, requesting new LOG mission.");
};

private _chopShopMarker = selectRandom _chopShops;
private _chopShopPos = getMarkerPos _chopShopMarker;
private _chopShopName = [_chopShopMarker] call A3A_fnc_localizar;

// Create mission markers
private _mrkTarget = createMarker [format ["LOG_Chop_Target_%1", random 100], _positionX];
_mrkTarget setMarkerShape "ICON";
_mrkTarget setMarkerType "mil_warning";
_mrkTarget setMarkerText localize "STR_A3A_Missions_LOG_Chop_marker_target";

private _mrkChopShop = createMarker [format ["LOG_Chop_Shop_%1", random 100], _chopShopPos];
_mrkChopShop setMarkerShape "ICON";
_mrkChopShop setMarkerType "loc_Bunker";
_mrkChopShop setMarkerText localize "STR_A3A_Missions_LOG_Chop_marker_shop";
_mrkChopShop setMarkerColor "ColorGreen";

// Create task
private _taskId = "LOG" + str A3A_taskCount;
[[teamPlayer, civilian], _taskId,
	[format [localize "STR_A3A_Missions_LOG_Chop_task_desc", getText (configFile >> "CfgVehicles" >> _targetVehicleClass >> "displayName"), _nameDest, _chopShopName, _displayTime],
	localize "STR_A3A_Missions_LOG_Chop_task_header", _mrkTarget],
	_positionX, false, 0, true, "Car", true
] call BIS_fnc_taskCreate;
[_taskId, "LOG", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

// Wait for players to get close
waitUntil {sleep 1; (dateToNumber date > _dateLimitNum) || (spawner getVariable _markerX == 0)};

private _vehicleStolen = false;
private _trackerActive = false;
private _targetVehicle = objNull;

if (spawner getVariable _markerX == 0) then {
	// Spawn the target vehicle
	private _pos = [_positionX, 10, 40, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
	_targetVehicle = createVehicle [_targetVehicleClass, _pos, [], 0, "NONE"];
	_targetVehicle setDir random 360;
	_targetVehicle lock 2; // Locked initially
	[_targetVehicle, _sideX] call A3A_fnc_AIVEHinit;
	_targetVehicle setVariable ["A3A_chopShopTarget", true, true];
	_targetVehicle setVariable ["A3A_chopShopDestination", _chopShopPos, true];
	_targetVehicle setVariable ["A3A_initialDamage", damage _targetVehicle, true];
	
	// Spawn guards
	private _groupX = createGroup _sideX;
	private _guardCount = if (_difficultX) then {4} else {2};
	private _guardClass = [_faction get "unitRifle"] call SCRT_fnc_unit_getTiered;
	
	for "_i" from 1 to _guardCount do {
		private _guard = [_groupX, _guardClass, _pos, [], 5, "NONE"] call A3A_fnc_createUnit;
		[_guard, ""] call A3A_fnc_NATOinit;
	};
	
	[_groupX, "Patrol_Area", 15, 30, 50, false, [], true] call A3A_fnc_patrolLoop;
	
	// Wait for vehicle to be stolen
	waitUntil {
		sleep 1;
		private _playerCrew = {(_x getVariable ["spawner", false]) && (side group _x == teamPlayer)} count crew _targetVehicle;
		if (_playerCrew > 0 && !_vehicleStolen) then {
			_vehicleStolen = true;
			_targetVehicle lock 0;
			
			// Start tracker alert after delay
			[_targetVehicle, _sideX, _difficultX] spawn {
				params ["_veh", "_side", "_difficult"];
				private _delay = if (_difficult) then {120} else {180}; // 2-3 minutes
				sleep _delay;
				
				if (alive _veh) then {
					[[localize "STR_A3A_Missions_LOG_Chop_tracker_header", localize "STR_A3A_Missions_LOG_Chop_tracker_text"], "orange"] remoteExecCall ["A3A_fnc_customHint", crew _veh];
					_veh setVariable ["A3A_trackerActive", true, true];
					
					// Spawn police pursuit
					private _vehPos = getPosATL _veh;
					private _pursuitGroup = createGroup A3A_faction_riv;
					private _pursuitVehClass = selectRandom (Faction(A3A_faction_riv) get "vehiclesPolice");
					private _spawnPos = [_vehPos, 300, 500, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
					private _pursuitVeh = createVehicle [_pursuitVehClass, _spawnPos, [], 0, "NONE"];
					
					private _policeClass = Faction(A3A_faction_riv) get "unitPolice";
					for "_i" from 1 to 3 do {
						private _cop = [_pursuitGroup, _policeClass, _spawnPos, [], 0, "NONE"] call A3A_fnc_createUnit;
						_cop assignAsDriver _pursuitVeh;
						_cop moveInDriver _pursuitVeh;
					};
					
					_pursuitGroup addVehicle _pursuitVeh;
					{_x reveal [_veh, 4]} forEach units _pursuitGroup;
					
					// Police aggression
					[A3A_faction_riv, 15, 45] remoteExec ["A3A_fnc_addAggression", 2];
				};
			};
		};
		
		(dateToNumber date > _dateLimitNum) || 
		(!alive _targetVehicle) || 
		(_targetVehicle distance _chopShopPos < 30)
	};
	
	if (alive _targetVehicle && {_targetVehicle distance _chopShopPos < 30}) then {
		// Success - delivered to chop shop
		[_taskId, "LOG", "SUCCEEDED"] call A3A_fnc_taskSetState;
		
		// Calculate condition bonus
		private _finalDamage = damage _targetVehicle;
		private _initialDamage = _targetVehicle getVariable ["A3A_initialDamage", 0];
		private _damageIncrease = _finalDamage - _initialDamage;
		private _conditionBonus = if (_damageIncrease < 0.1) then {1.5} else {if (_damageIncrease < 0.3) then {1.2} else {1.0}};
		
		if (_conditionBonus > 1.0) then {
			[[localize "STR_A3A_Missions_LOG_Chop_bonus_header", format [localize "STR_A3A_Missions_LOG_Chop_bonus_text", round ((_conditionBonus - 1) * 100)]], "green"] remoteExecCall ["A3A_fnc_customHint", crew _targetVehicle];
		};
		
		if (_difficultX) then {
			{
				[25, _x] call A3A_fnc_addScorePlayer;
				[round (800 * _conditionBonus), _x] call A3A_fnc_addMoneyPlayer;
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[8, theBoss] call A3A_fnc_addScorePlayer;
			[round (400 * _conditionBonus), theBoss, true] call A3A_fnc_addMoneyPlayer;
		} else {
			{
				[15, _x] call A3A_fnc_addScorePlayer;
				[round (500 * _conditionBonus), _x] call A3A_fnc_addMoneyPlayer;
			} forEach (call SCRT_fnc_misc_getRebelPlayers);
			[5, theBoss] call A3A_fnc_addScorePlayer;
			[round (250 * _conditionBonus), theBoss, true] call A3A_fnc_addMoneyPlayer;
		};
		
		// Delete vehicle after processing
		sleep 5;
		deleteVehicle _targetVehicle;
	} else {
		[_taskId, "LOG", "FAILED"] call A3A_fnc_taskSetState;
		if (_vehicleStolen) then {
			[-15, theBoss] call A3A_fnc_addScorePlayer;
		};
	};
	
	sleep 30;
	{deleteVehicle _x} forEach units _groupX;
	deleteGroup _groupX;
};

deleteMarker _mrkTarget;
deleteMarker _mrkChopShop;

[_taskId, "LOG", 1200] spawn A3A_fnc_taskDelete;
