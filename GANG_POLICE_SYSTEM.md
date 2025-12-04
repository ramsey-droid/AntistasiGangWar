# Police System Integration Guide

## Overview
The police system transforms rivals into a dynamic law enforcement faction in gang warfare mode. Police respond to gang activity with escalating force levels (wanted stars/heat system).

## Heat Level System

### Heat Levels (0-5)
- **Level 0**: No heat - Routine patrols only
- **Level 1**: Low heat - Increased patrols, police investigating
- **Level 2**: Medium heat - Active search, patrol cars hunting
- **Level 3**: High heat - SWAT teams deployed
- **Level 4**: Very high heat - Helicopters (if not primal mode) and roadblocks
- **Level 5**: Maximum heat - Full police assault (rivals encounter system)

### Heat Decay
- Heat naturally decays by 1 level every 5 minutes of low activity
- Heat level is reset when police response timer is active
- Maximum heat (level 5) triggers major police assault

## Triggering Police Heat

### Integration Points
Add heat increases to these existing events:

#### Territory Changes
```sqf
// In fn_markerChange.sqf when gang captures territory
if (_newOwner == teamPlayer) then {
    [2, "Territory takeover"] call A3A_fnc_raisePoliceHeat;
};
```

#### Attacking Enemy Positions
```sqf
// In attack missions when assault begins
[1, "Assault on gang territory"] call A3A_fnc_raisePoliceHeat;
```

#### Destroying Vehicles/Killing Enemies
```sqf
// In vehKilledOrCaptured when gang destroys rival/occupier vehicle
if (_victimSide in [Occupants, Invaders] && _killerSide == teamPlayer) then {
    [1, "Vehicle destruction"] call A3A_fnc_raisePoliceHeat;
};
```

#### Major Incidents
```sqf
// HQ attacks, convoys, large firefights
[3, "Major incident"] call A3A_fnc_raisePoliceHeat;
```

#### Crimes in Cities
```sqf
// Civilian casualties, property destruction in cities
if (_location in citiesX) then {
    [2, "Civil disturbance"] call A3A_fnc_raisePoliceHeat;
};
```

## Police Stations

Police don't own bases permanently but respond from "police stations":
- 3-6 police stations are randomly selected from available outposts/milbases
- Police spawn from nearest station to incident
- Stored in `A3A_policeStations` array

## Response Types

### Level 1-2: Patrol Cars
- Basic police units in cars
- Patrol around incident area
- Use rivals faction "vehiclesRivalsCars"

### Level 3: SWAT Teams
- Heavy police units in APCs
- Actively hunt gang members
- Use rivals faction "vehiclesRivalsAPCs"

### Level 4: Helicopters
- Air support (disabled in primal mode)
- Circle and search from above
- Use rivals faction "vehiclesRivalsHelis"

### Level 5: Full Assault
- Uses existing rivals encounter system
- Maximum police response
- Equivalent to rivals attacks

## Implementation Example

### fn_markerChange.sqf Integration
```sqf
// After territory capture code
if (_winner == teamPlayer && _marker in (outposts + milbases + resourcesX + factories)) then {
    // Gang warfare: Raise police heat for capturing territory
    private _gangMode = !(isNil "A3A_gangData") && {A3A_gangData getOrDefault ["enabled", false]};
    if (_gangMode && !areRivalsDefeated) then {
        private _heatAmount = call {
            if (_marker in milbases) exitWith { 3 }; // Major base = big heat
            if (_marker in outposts) exitWith { 2 }; // Outpost = medium heat
            1 // Resource/factory = low heat
        };
        
        private _locationTerm = [_marker] call A3A_fnc_localizar;
        [_heatAmount, format ["Captured %1", _locationTerm]] call A3A_fnc_raisePoliceHeat;
    };
};
```

### Mission Success Integration
```sqf
// In mission completion code
if (_missionType in ["AS", "DEF_HQ", "LOG"]) then {
    private _gangMode = !(isNil "A3A_gangData") && {A3A_gangData getOrDefault ["enabled", false]};
    if (_gangMode && !areRivalsDefeated) then {
        [2, format ["%1 mission completed", _missionType]] call A3A_fnc_raisePoliceHeat;
    };
};
```

### Convoy Destruction
```sqf
// When convoy is destroyed
private _gangMode = !(isNil "A3A_gangData") && {A3A_gangData getOrDefault ["enabled", false]};
if (_gangMode && !areRivalsDefeated) then {
    [3, "Convoy destroyed"] call A3A_fnc_raisePoliceHeat;
};
```

## Technical Details

### Global Variables
- `A3A_policeHeatLevel` - Current heat level (0-5)
- `A3A_policeHeatDecayTime` - Time when next heat decay occurs
- `A3A_lastPoliceResponse` - Last time police spawned
- `A3A_policeStations` - Array of police station markers

### Initialization
Police system initialized by `fn_checkGangMode` after gang creation:
```sqf
if (_gangWarfareMode && !areRivalsDefeated) then {
    [] call A3A_fnc_initPoliceSystem;
};
```

### Compatibility
- Works with existing rivals system
- Disabled when rivals are defeated
- Only active in gang warfare mode
- Respects primal mode (no helicopters in 1700s)
- Uses rivals faction templates for units/vehicles

## Testing

1. Enable gang warfare mode
2. Capture a territory → Heat level 1-2
3. Wait and watch for police patrols
4. Capture more territories → Heat level 3-4
5. Observe SWAT teams and helicopters
6. Keep causing trouble → Heat level 5 triggers full assault
7. Lay low for 15+ minutes → Heat decays naturally

## Future Enhancements

Potential additions:
- Roadblocks at heat level 4+
- Wanted posters/APB system
- Police pursuing fleeing gang members
- Bribes to reduce heat
- Safe houses to hide from police
- Police chatter on radio
