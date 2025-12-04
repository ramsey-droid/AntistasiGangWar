# Gang Warfare - UI Integration Guide

## Overview
The gang warfare system automatically translates military terminology to gang slang when enabled. This document explains how to integrate gang-friendly terminology into existing UI code.

## Core Functions

### `A3A_fnc_getGangTerm`
Translates generic military terms to gang slang.

**Usage:**
```sqf
// In any UI text or hint
private _locationTerm = ["Outpost"] call A3A_fnc_getGangTerm;  // Returns "Stash House" in gang mode
private _actionTerm = ["Attack"] call A3A_fnc_getGangTerm;     // Returns "Hit" in gang mode

// In formatted strings
hint format ["Defend the %1!", ["HQ"] call A3A_fnc_getGangTerm];  // "Defend the Hideout!"
```

### `A3A_fnc_getFactionDisplayName`
Gets gang-appropriate faction names.

**Usage:**
```sqf
// Get faction name with automatic gang conversion
private _invName = ["inv"] call A3A_fnc_getFactionDisplayName;  // "The Southside Gang" style in gang mode
private _occName = ["occ"] call A3A_fnc_getFactionDisplayName;  // "The Westside Gang" style in gang mode
private _rivName = ["riv"] call A3A_fnc_getFactionDisplayName;  // "The Police" in gang mode
private _rebName = ["reb"] call A3A_fnc_getFactionDisplayName;  // Player's gang name

// Get raw faction name (bypass gang conversion)
private _rawName = ["inv", true] call A3A_fnc_getFactionDisplayName;
```

## Available Term Translations

### Locations
- HQ → Hideout
- Outpost → Stash House
- Airbase/Airport → Compound
- Military Base → Enemy Territory
- Seaport → Docks
- Factory → Warehouse
- Resource → Front Business
- City → Neighborhood
- Town → Block
- Village → Hood

### Units
- Soldier(s) → Gang Member(s)
- Squad → Crew
- Rifleman → Enforcer
- Officer → Lieutenant
- Commander → Boss
- Sniper → Hitman
- Engineer → Mechanic
- Medic → Doc
- Rebel(s) → Gang Member(s) / The Gang

### Actions
- Attack → Hit
- Defend → Hold Down
- Patrol → Cruise
- Garrison → Posted Up
- Reinforcements → Backup
- Mission → Job
- Operation → Play
- Assault → Raid
- Ambush → Setup
- Deploy → Roll Out

### Vehicles
- Truck(s) → Van(s)
- Transport → Ride
- Vehicle(s) → Whip(s)
- Helicopter(s) → Chopper(s)
- Tank → Beast

### Resources
- Manpower → Muscle
- HR → Recruits
- Money → Cash
- Funds → Bankroll
- Resources → Goods
- Supply → Stash
- Arsenal → Armory

### Combat
- Enemy/Enemies → Rival Gang(s)
- Hostile(s) → Opposition
- Target → Mark
- QRF → Response Team

### Territory
- Capture → Take Over
- Control → Own
- Zone → Turf
- Territory → Turf
- Sector → District
- Frontline → Hot Zone

## Integration Examples

### Example 1: Updating Marker Labels
**Before:**
```sqf
_markerText = format ["Outpost %1", _factionName];
```

**After:**
```sqf
_markerText = format ["%1 %2", 
    ["Outpost"] call A3A_fnc_getGangTerm,
    [_factionType] call A3A_fnc_getFactionDisplayName
];
```

### Example 2: Mission Briefings
**Before:**
```sqf
hint format ["Attack the enemy outpost to weaken their garrison."];
```

**After:**
```sqf
hint format ["%1 the enemy %2 to weaken their %3.",
    ["Attack"] call A3A_fnc_getGangTerm,
    ["Outpost"] call A3A_fnc_getGangTerm,
    ["Garrison"] call A3A_fnc_getGangTerm
];
// Result in gang mode: "Hit the enemy Stash House to weaken their Posted Up."
```

### Example 3: Radio Communications
**Before:**
```sqf
[petros, "announce", format ["The invaders are reinforcing the outpost!"]] remoteExec ["A3A_fnc_commsMP"];
```

**After:**
```sqf
private _msg = format ["%1 are bringing %2 to the %3!",
    ["inv"] call A3A_fnc_getFactionDisplayName,
    ["Reinforcements"] call A3A_fnc_getGangTerm,
    ["Outpost"] call A3A_fnc_getGangTerm
];
[petros, "announce", _msg] remoteExec ["A3A_fnc_commsMP"];
// Result: "The Southside Gang are bringing Backup to the Stash House!"
```

### Example 4: Faction-Specific References
**Before:**
```sqf
private _text = format ["%1 forces are attacking!", A3A_faction_inv get "name"];
```

**After:**
```sqf
private _text = format ["%1 are coming for us!", ["inv"] call A3A_fnc_getFactionDisplayName];
```

## Faction Name Behavior in Gang Mode

### Rebels (reb)
- Returns player's custom gang name from gang creation dialog
- Example: "The Vatos Locos", "Crimson Kings", etc.

### Invaders (inv)
- Converts to rival gang format
- Uses actual faction name but frames it as a gang
- Example: "The CSAT" → keeps name but context is gang-oriented

### Occupiers (occ)
- Converts to another rival gang format
- Similar to invaders
- Example: "The NATO" → keeps name but context is gang-oriented

### Rivals (riv)
- Becomes "The Police" if not already police-themed
- If faction is already police/gendarmerie, keeps original name
- Example: "ION PMC" → "The Police"
- Example: "Gendarmerie" → "Gendarmerie" (already police)

## Best Practices

1. **Always use the translation functions** for user-facing text
2. **Don't translate code/internal strings** - only UI text
3. **Check for nil** when gang mode might not be initialized yet
4. **Combine terms** naturally: "Hit the Stash House" not "Hit the stash house"
5. **Keep context** - some military terms work in gang context (weapon names, etc.)

## Files to Update

High-priority files for gang terminology integration:
- Marker update functions (`fn_markerChange.sqf`, `fn_mrkUpdate.sqf`)
- City info displays (`fn_cityinfo.sqf`)
- Radio communications (various `fn_commsMP` calls)
- Mission/task descriptions
- HQ/Commander menu UI
- Notification systems
- Petros dialogue

## Testing

Enable gang mode and check:
1. Map marker labels
2. Radio messages from Petros
3. Mission briefings and task descriptions
4. City hover information
5. Commander menu faction names
6. Notification messages
