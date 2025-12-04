/*
Gang Warfare: Trigger Police Response
    Monitors combat activity and automatically triggers police response when gangs fight.
    This should be called from damage handlers, base attacks, etc.

Arguments:
    0. <POSITION> Position of the incident
    1. <SIDE> Side causing the incident (police will target them)
    2. <STRING> Incident type ("base_attack", "gang_fight", "civilian_casualty", "civilian_report", "vehicle_explosion", "gunfire")

Return Value:
    <BOOL> True if police were called, false otherwise

Scope: Server
Environment: Any
Public: Yes

Example:
    [_position, teamPlayer, "base_attack"] call A3A_fnc_triggerPoliceResponse;
*/

if (!isServer) exitWith {false};
if (!canSuspend) exitWith {
    _this spawn A3A_fnc_triggerPoliceResponse;
    false
};

params ["_position", "_attackingSide", ["_incidentType", "unknown"]];

// Calculate chance of police response based on police aggression level
// Police aggression ranges from 0-100+
// Base 20% chance, +0.6% per point of aggression (caps at 100%)
private _baseChance = 20 + (aggressionPolice * 0.6);
private _responseChance = (_baseChance min 100) max 20;

// Roll for response
if (random 100 > _responseChance) exitWith {
    false // Police not responding this time
};

// Don't spawn police if they're already responding nearby
private _existingResponse = allGroups select {
    (_x getVariable ["A3A_policeResponse", false]) &&
    {(leader _x) distance _position < 1000}
};

if (count _existingResponse >= 3) exitWith {
    false // Too many police already present
};

// Calculate response level based on incident type
private _responseLevel = call {
    switch (_incidentType) do {
        case "base_attack": { 4 }; // Heavy response for base attacks
        case "gang_fight": { 3 };  // Moderate response for gang fights
        case "civilian_casualty": { 3 }; // Moderate-heavy response for civilian deaths
        case "civilian_report": { 2 }; // Light-moderate response for civilian tips
        case "vehicle_explosion": { 2 }; // Light response for explosions
        case "gunfire": { 1 };     // Minimal response for shots fired
        default { 2 };             // Default moderate response
    };
};

// Add random variation (30% chance to increase by 1 level)
if (random 100 < 30) then {
    _responseLevel = (_responseLevel + 1) min 5;
};

// Delay response slightly (police take time to arrive)
private _responseDelay = 30 + random 60; // 30-90 seconds

// Notify players that police are responding (vanilla mission style)
private _policeFactionName = FactionGet(riv, "name");
private _notificationText = call {
    switch (_incidentType) do {
        case "base_attack": { format ["%1 SWAT units are responding to the attack!", _policeFactionName] };
        case "gang_fight": { format ["%1 police are responding to gang violence in the area!", _policeFactionName] };
        case "civilian_casualty": { format ["%1 are responding to reports of civilian casualties!", _policeFactionName] };
        case "civilian_report": { format ["%1 are investigating after a civilian report!", _policeFactionName] };
        case "vehicle_explosion": { format ["%1 are responding to reports of an explosion!", _policeFactionName] };
        case "gunfire": { format ["%1 are investigating gunfire in the area!", _policeFactionName] };
        default { format ["%1 are responding to criminal activity!", _policeFactionName] };
    };
};

["TaskFailed", ["", _notificationText]] remoteExec ["BIS_fnc_showNotification", teamPlayer];

// Gang Warfare: Increase police aggression when they respond to incidents
private _aggroIncrease = call {
    switch (_incidentType) do {
        case "base_attack": { 8 };          // Major criminal activity
        case "gang_fight": { 5 };           // Gang violence
        case "civilian_casualty": { 10 };   // Killing civilians heavily increases police heat
        case "civilian_report": { 3 };      // Civilian tips increase heat moderately
        case "vehicle_explosion": { 3 };    // Property damage
        case "gunfire": { 2 };              // Minor disturbance
        default { 3 };                      // Default moderate increase
    };
};
[Rivals, _aggroIncrease, 30] remoteExec ["A3A_fnc_addPoliceAggression", 2];

sleep _responseDelay;

// Spawn police response - inline code since A3A_fnc_policeResponse isn't registered yet
_responseLevel = (_responseLevel min 5) max 1;
private _policeFaction = A3A_faction_riv;

// Police spawn as the OPPOSITE side from the attacker (enemy of attacker)
// This ensures police fight against whoever caused the incident
private _policeSide = call {
    if (_attackingSide == Occupants) exitWith { Invaders };
    if (_attackingSide == Invaders) exitWith { Occupants };
    if (_attackingSide == teamPlayer) exitWith { selectRandom [Occupants, Invaders] }; // Random gang if rebels attacked
    selectRandom [Occupants, Invaders] // Default random
};

// Scale with war tier
private _tierBonus = floor (tierWar / 3);
_responseLevel = (_responseLevel + _tierBonus) min 5;

// Response force size
private _squadCount = _responseLevel;
private _vehicleCount = (_responseLevel - 1) max 0;
private _heliCount = 0;

// High-tier responses (4-5) get helicopter support
if (_responseLevel >= 4 && {random 100 < 60}) then {
    _heliCount = 1;
    if (_responseLevel >= 5 && {random 100 < 40}) then {
        _heliCount = 2; // SWAT deployment - dual helicopters
    };
};

// Spawn squads - use SWAT groups for Rivals faction
for "_i" from 1 to _squadCount do {
    private _spawnPos = [_position, 150, 400, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
    private _groupTypesArray = _policeFaction get "groupsSWATSentry";
    private _groupType = selectRandom _groupTypesArray;
    private _group = [_spawnPos, _policeSide, _groupType] call A3A_fnc_spawnGroup;
    
    if (!isNull _group) then {
        _group setBehaviourStrong "AWARE";
        [_group, "Patrol_Attack", 0, 200, 500, true, _position, true] call A3A_fnc_patrolLoop;
        _group setVariable ["A3A_policeResponse", true, true];
    };
};

// Spawn vehicles with crews
for "_i" from 1 to _vehicleCount do {
    private _vehType = selectRandom (_policeFaction get "vehiclesRivalsCars");
    private _spawnPos = [_position, 200, 500, 5, 0, 0.3, 0] call BIS_fnc_findSafePos;
    private _vehicleData = [_spawnPos, 0, _vehType, Rivals] call A3A_fnc_RivalsSpawnVehicle;
    private _vehicle = _vehicleData select 0;
    
    if (!isNull _vehicle) then {
        private _vehGroup = _vehicleData select 2;
        if (!isNull _vehGroup) then {
            {_x disableAI "MINEDETECTION"} forEach (units _vehGroup);
            _vehicle allowCrewInImmobile true;
            
            _vehGroup setBehaviourStrong "AWARE";
            _vehGroup setCombatMode "RED";
            
            // Create road waypoints from spawn to target (same as vanilla counterattacks)
            [getPosATL _vehicle, _position, _vehGroup] call A3A_fnc_WPCreate;
            
            // Convert final waypoint to Search and Destroy
            private _attackWP = [_vehGroup, count waypoints _vehGroup - 1];
            _attackWP setWaypointType "SAD";
            _attackWP setWaypointBehaviour "COMBAT";
            
            _vehGroup setVariable ["A3A_policeResponse", true, true];
            [_vehicle, "Police"] spawn A3A_fnc_inmuneConvoy;
        };
    };
};

// Spawn helicopters with SWAT teams
for "_i" from 1 to _heliCount do {
    private _heliTypes = _policeFaction get "vehiclesRivalsHelis";
    if (count _heliTypes == 0) exitWith {}; // No helicopters available
    
    private _heliType = selectRandom _heliTypes;
    private _spawnPos = [_position, 800, 1200, 10, 0, 0.3, 0] call BIS_fnc_findSafePos;
    _spawnPos set [2, 100]; // Spawn at altitude
    
    private _heliData = [_spawnPos, 0, _heliType, Rivals] call A3A_fnc_RivalsSpawnVehicle;
    private _heli = _heliData select 0;
    
    if (!isNull _heli) then {
        private _heliCrew = _heliData select 2;
        
        // Create SWAT cargo team
        private _swatGroupTypes = _policeFaction get "groupsSWATFireteam";
        if (count _swatGroupTypes > 0) then {
            private _swatGroup = [_spawnPos, _policeSide, selectRandom _swatGroupTypes] call A3A_fnc_spawnGroup;
            
            if (!isNull _swatGroup) then {
                // Load SWAT team into helicopter
                {
                    _x assignAsCargo _heli;
                    _x moveInCargo _heli;
                    [_x] call A3A_fnc_NATOinit;
                } forEach units _swatGroup;
                
                // Helicopter combat landing behavior
                _heliCrew setBehaviourStrong "AWARE";
                _heliCrew setCombatMode "YELLOW";
                _heliCrew setVariable ["A3A_policeResponse", true, true];
                _swatGroup setVariable ["A3A_policeResponse", true, true];
                
                // Use vanilla combat landing logic
                private _landPos = [_position, 100, 200, 10, 0, 0.3, 0] call BIS_fnc_findSafePos;
                [_heli, _heliCrew, _swatGroup, _position, _spawnPos, _landPos] spawn A3A_fnc_combatLanding;
            };
        };
    };
};

true
