#include "..\..\script_component.hpp"
FIX_LINE_NUMBERS()

// Gang Warfare: Smuggle weapons shipment through police checkpoints
params ["_markerX"];

if (!isServer and hasInterface) exitWith {};

private _difficultX = random 10 < tierWar;
private _positionX = getMarkerPos _markerX;
private _posbase = getMarkerPos respawnTeamPlayer;

private _limit = if (_difficultX) then {
	60 call SCRT_fnc_misc_getTimeLimit
} else {
	90 call SCRT_fnc_misc_getTimeLimit
};
_limit params ["_dateLimitNum", "_displayTime"];

// Find smuggler location (coast or airfield)
private _smugglerLocations = (seaports + airportsX) select {
	sidesX getVariable [_x, sideUnknown] != teamPlayer &&
	{_x distance _positionX > 1000} &&
	{_x distance _positionX < 4000}
};

if (count _smugglerLocations == 0) exitWith {
	["SUPP"] remoteExec ["A3A_fnc_missionRequest", 2];
	Error("No valid smuggler location found, requesting new SUPP mission.");
};

private _smugglerMarker = selectRandom _smugglerLocations;
private _smugglerPos = getMarkerPos _smugglerMarker;
private _smugglerName = [_smugglerMarker] call A3A_fnc_localizar;

// Find delivery location (our territory)
private _deliveryLocations = (resourcesX + factories) select {
	sidesX getVariable [_x, sideUnknown] == teamPlayer &&
	{_x distance _smugglerPos > 800}
};

if (count _deliveryLocations == 0) exitWith {
	["SUPP"] remoteExec ["A3A_fnc_missionRequest", 2];
	Error("No valid delivery location found, requesting new SUPP mission.");
};

private _deliveryMarker = selectRandom _deliveryLocations;
private _deliveryPos = getMarkerPos _deliveryMarker;
private _deliveryName = [_deliveryMarker] call A3A_fnc_localizar;

// Create markers
private _mrkPickup = createMarker [format ["SUPP_Contraband_Pickup_%1", random 100], _smugglerPos];
_mrkPickup setMarkerShape "ICON";
_mrkPickup setMarkerType "mil_pickup";
_mrkPickup setMarkerText localize "STR_A3A_Missions_SUPP_Contraband_marker_pickup";
_mrkPickup setMarkerColor "ColorYellow";

private _mrkDelivery = createMarker [format ["SUPP_Contraband_Delivery_%1", random 100], _deliveryPos];
_mrkDelivery setMarkerShape "ICON";
_mrkDelivery setMarkerType "loc_bunker";
_mrkDelivery setMarkerText localize "STR_A3A_Missions_SUPP_Contraband_marker_delivery";
_mrkDelivery setMarkerColor "ColorGreen";

// Create task
private _taskId = "SUPP" + str A3A_taskCount;
[[teamPlayer, civilian], _taskId,
	[format [localize "STR_A3A_Missions_SUPP_Contraband_task_desc", _smugglerName, _deliveryName, _displayTime],
	localize "STR_A3A_Missions_SUPP_Contraband_task_header", _mrkPickup],
	_smugglerPos, false, 0, true, "rearm", true
] call BIS_fnc_taskCreate;
[_taskId, "SUPP", "CREATED"] remoteExecCall ["A3A_fnc_taskUpdate", 2];

// Spawn weapons crate at pickup
private _crateType = "Box_IND_Wps_F";
private _crate = _crateType createVehicle _smugglerPos;
_crate setVariable ["A3A_contrabandCrate", true, true];
_crate setVariable ["A3A_deliveryDestination", _deliveryPos, true];
clearWeaponCargoGlobal _crate;
clearMagazineCargoGlobal _crate;
clearItemCargoGlobal _crate;
clearBackpackCargoGlobal _crate;

// Add valuable weapons
if (_difficultX) then {
	// High-tier weapons
	private _weapons = [
		selectRandom (A3A_faction_reb get "rifles"),
		selectRandom (A3A_faction_reb get "machineGuns"),
		selectRandom (A3A_faction_reb get "sniperRifles")
	];
	{_crate addWeaponCargoGlobal [_x, 5]} forEach _weapons;
} else {
	// Medium-tier weapons
	private _weapons = [
		selectRandom (A3A_faction_reb get "rifles"),
		selectRandom (A3A_faction_reb get "SMGs")
	];
	{_crate addWeaponCargoGlobal [_x, 8]} forEach _weapons;
};

[_crate] remoteExec ["SCRT_fnc_common_addActionMove", [teamPlayer, civilian], _crate];

// Create police checkpoints along route
private _checkpoints = [];
private _checkpointCount = if (_difficultX) then {2} else {1};

for "_i" from 1 to _checkpointCount do {
	private _progress = (_i / (_checkpointCount + 1));
	private _checkpointPos = _smugglerPos vectorAdd ((_deliveryPos vectorDiff _smugglerPos) vectorMultiply _progress);
	_checkpointPos = [_checkpointPos, 50, 150, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
	
	// Create checkpoint marker
	private _mrkCheckpoint = createMarker [format ["SUPP_Checkpoint_%1_%2", random 100, _i], _checkpointPos];
	_mrkCheckpoint setMarkerShape "ELLIPSE";
	_mrkCheckpoint setMarkerSize [40, 40];
	_mrkCheckpoint setMarkerColor "ColorRed";
	_mrkCheckpoint setMarkerBrush "Border";
	_mrkCheckpoint setMarkerAlpha 0.5;
	_checkpoints pushBack [_checkpointPos, _mrkCheckpoint];
	
	// Spawn police checkpoint
	private _checkpointGroup = createGroup A3A_faction_riv;
	private _policeClass = Faction(A3A_faction_riv) get "unitPolice";
	private _copCount = if (_difficultX) then {4} else {3};
	
	for "_j" from 1 to _copCount do {
		private _cop = [_checkpointGroup, _policeClass, _checkpointPos, [], 8, "NONE"] call A3A_fnc_createUnit;
		[_cop, ""] call A3A_fnc_NATOinit;
	};
	
	// Add roadblock vehicles
	private _roadblockVeh = (selectRandom (Faction(A3A_faction_riv) get "vehiclesPolice")) createVehicle _checkpointPos;
	_roadblockVeh setDir (random 360);
	
	[_checkpointGroup, "Patrol_Area", 20, 40, 60, false, [], true] call A3A_fnc_patrolLoop;
	_checkpointGroup setVariable ["A3A_checkpointPos", _checkpointPos, true];
	_checkpointGroup setVariable ["A3A_canBribe", true, true];
};

// Monitor crate progress
private _crateDelivered = false;
private _rivalAmbush = false;

waitUntil {
	sleep 2;
	
	// Check if crate being transported
	private _vehicle = objNull;
	{
		if (_crate in (ropeAttachedObjects _x) || {_crate in (_x call A3A_fnc_getVehicleCargo)}) exitWith {_vehicle = _x};
	} forEach vehicles;
	
	// Random rival gang ambush
	if (!_rivalAmbush && {!isNull _vehicle} && {random 100 < 30}) then {
		_rivalAmbush = true;
		[_vehicle, _smugglerPos, _deliveryPos, _difficultX] spawn {
			params ["_veh", "_start", "_end", "_difficult"];
			
			sleep (120 + random 180); // 2-5 minutes
			
			if (alive _veh) then {
				private _vehPos = getPosATL _veh;
				private _ambushPos = [_vehPos, 100, 200, 5, 0, 0.3, 0] call BIS_Fnc_findSafePos;
				
				[[localize "STR_A3A_Missions_SUPP_Contraband_ambush_header", localize "STR_A3A_Missions_SUPP_Contraband_ambush_text"], "red"] remoteExecCall ["A3A_fnc_customHint", crew _veh];
				
				// Spawn rival gang ambushers
				private _ambushSide = if (random 2 < 1) then {Occupants} else {Invaders};
				private _ambushGroup = createGroup _ambushSide;
				private _groupType = if (_difficult) then {
					selectRandom ([Faction(_ambushSide), "groupsTierMedium"] call SCRT_fnc_unit_flattenTier)
				} else {
					selectRandom ([Faction(_ambushSide), "groupsTierSmall"] call SCRT_fnc_unit_flattenTier)
				};
				
				private _ambushers = [_ambushPos, _ambushSide, _groupType] call A3A_fnc_spawnGroup;
				{[_x, ""] call A3A_fnc_NATOinit} forEach units _ambushers;
				{_x reveal [_veh, 4]} forEach units _ambushers;
			};
		};
	};
	
	(dateToNumber date > _dateLimitNum) ||
	(!alive _crate) ||
	(_crate distance _deliveryPos < 30)
};

if (alive _crate && {_crate distance _deliveryPos < 30}) then {
	// Success - weapons delivered
	[_taskId, "SUPP", "SUCCEEDED"] call A3A_fnc_taskSetState;
	
	[[localize "STR_A3A_Missions_SUPP_Contraband_success_header", localize "STR_A3A_Missions_SUPP_Contraband_success_text"], "green"] remoteExecCall ["A3A_fnc_customHint", call SCRT_fnc_misc_getRebelPlayers];
	
	// Transfer weapons to arsenal/storage
	// TODO: Could integrate with arsenal system
	
	if (_difficultX) then {
		{
			[35, _x] call A3A_fnc_addScorePlayer;
			[900, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[12, theBoss] call A3A_fnc_addScorePlayer;
		[450, theBoss, true] call A3A_fnc_addMoneyPlayer;
	} else {
		{
			[20, _x] call A3A_fnc_addScorePlayer;
			[600, _x] call A3A_fnc_addMoneyPlayer;
		} forEach (call SCRT_fnc_misc_getRebelPlayers);
		[8, theBoss] call A3A_fnc_addScorePlayer;
		[300, theBoss, true] call A3A_fnc_addMoneyPlayer;
	};
	
	sleep 5;
	deleteVehicle _crate;
} else {
	// Failed
	[_taskId, "SUPP", "FAILED"] call A3A_fnc_taskSetState;
	if (_difficultX) then {
		[-25, theBoss] call A3A_fnc_addScorePlayer;
	} else {
		[-15, theBoss] call A3A_fnc_addScorePlayer;
	};
};

sleep 10;
deleteMarker _mrkPickup;
deleteMarker _mrkDelivery;
{deleteMarker (_x select 1)} forEach _checkpoints;
if (!isNull _crate) then {deleteVehicle _crate};

[_taskId, "SUPP", 1200] spawn A3A_fnc_taskDelete;
