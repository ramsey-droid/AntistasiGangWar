# Gang Warfare UI Integration - Sample Patches

This file shows example code changes to integrate gang terminology into existing UI.
These are REFERENCE examples - you can apply these patterns throughout the codebase.

## Example 1: Marker Labels (fn_mrkUpdate.sqf)

### Original Code (lines 37-42):
```sqf
private _mrkText = call {
    if (_marker in airportsX) exitWith { format [localize "STR_airbase", _faction get "name"] };
    if (_marker in outposts) exitWith { format [localize "STR_outpost", _faction get "name"] };
    if (_marker in resourcesX) exitWith { localize "STR_resources" };
    if (_marker in factories) exitWith { localize "STR_factory" };
    if (_marker in milbases) exitWith { format [localize "STR_milbase", _faction get "name"] };
```

### Gang-Friendly Version:
```sqf
// Determine faction type for gang name conversion
private _factionType = call {
    if (_mrkSide == teamPlayer) exitWith { "reb" };
    if (_mrkSide == Invaders) exitWith { "inv" };
    if (_mrkSide == Occupants) exitWith { "occ" };
    "unk"
};

private _factionDisplayName = [_factionType] call A3A_fnc_getFactionDisplayName;

private _mrkText = call {
    if (_marker in airportsX) exitWith { 
        format ["%1 %2", 
            ["Airbase"] call A3A_fnc_getGangTerm,
            _factionDisplayName
        ] 
    };
    if (_marker in outposts) exitWith { 
        format ["%1 %2", 
            ["Outpost"] call A3A_fnc_getGangTerm,
            _factionDisplayName
        ] 
    };
    if (_marker in resourcesX) exitWith { 
        ["Resources"] call A3A_fnc_getGangTerm 
    };
    if (_marker in factories) exitWith { 
        ["Factory"] call A3A_fnc_getGangTerm 
    };
    if (_marker in milbases) exitWith { 
        format ["%1 %2", 
            ["Military Base"] call A3A_fnc_getGangTerm,
            _factionDisplayName
        ] 
    };
```

Result in gang mode:
- "Compound The Southside Gang" (Airbase)
- "Stash House The Westside Gang" (Outpost)
- "Warehouse" (Factory)
- "Enemy Territory The Southside Gang" (Military Base)

---

## Example 2: City Information (fn_cityinfo.sqf)

### Original Code (lines 80-87):
```sqf
_textX = format [localize "STR_A3A_cityinfo_text_1",_siteX,_numCiv,_prestigeOPFOR,_prestigeBLUFOR,"%",FactionGet(occ,"name"),FactionGet(reb,"name")];
_positionX = getMarkerPos _siteX;
_result = switch (_power) do {
    case teamPlayer: {FactionGet(reb,"name")};
    case Occupants: {FactionGet(occ,"name")};
    case Invaders: {FactionGet(inv,"name")};
    default {"NONE"};
};
```

### Gang-Friendly Version:
```sqf
_textX = format [localize "STR_A3A_cityinfo_text_1",
    _siteX,
    _numCiv,
    _prestigeOPFOR,
    _prestigeBLUFOR,
    "%",
    ["occ"] call A3A_fnc_getFactionDisplayName,
    ["reb"] call A3A_fnc_getFactionDisplayName
];

_positionX = getMarkerPos _siteX;
_result = switch (_power) do {
    case teamPlayer: {["reb"] call A3A_fnc_getFactionDisplayName};
    case Occupants: {["occ"] call A3A_fnc_getFactionDisplayName};
    case Invaders: {["inv"] call A3A_fnc_getFactionDisplayName};
    default {"NONE"};
};
```

---

## Example 3: Radio Communications

### Original Pattern:
```sqf
[petros, "announce", format ["The invaders are attacking the outpost!"]] remoteExec ["A3A_fnc_commsMP"];
```

### Gang-Friendly Pattern:
```sqf
private _msg = format ["%1 are hitting the %2!",
    ["inv"] call A3A_fnc_getFactionDisplayName,
    ["Outpost"] call A3A_fnc_getGangTerm
];
[petros, "announce", _msg] remoteExec ["A3A_fnc_commsMP"];
```

Result: "The Southside Gang are hitting the Stash House!"

---

## Example 4: Mission Briefings

### Original Pattern:
```sqf
_briefing = format ["Attack the enemy outpost at %1. Destroy all garrison forces.", _markerName];
```

### Gang-Friendly Pattern:
```sqf
_briefing = format ["%1 the enemy %2 at %3. Take out all their %4.",
    ["Attack"] call A3A_fnc_getGangTerm,
    ["Outpost"] call A3A_fnc_getGangTerm,
    _markerName,
    ["Garrison"] call A3A_fnc_getGangTerm
];
```

Result: "Hit the enemy Stash House at Alpha. Take out all their Posted Up."

---

## Example 5: Notification Messages

### Original Pattern:
```sqf
["TaskSucceeded", ["", format ["Enemy reinforcements eliminated!"]]] remoteExec ["BIS_fnc_showNotification"];
```

### Gang-Friendly Pattern:
```sqf
["TaskSucceeded", ["", format ["%1 %2 eliminated!", 
    ["Enemy"] call A3A_fnc_getGangTerm,
    ["Reinforcements"] call A3A_fnc_getGangTerm
]]] remoteExec ["BIS_fnc_showNotification"];
```

Result: "Rival Gang Backup eliminated!"

---

## Integration Checklist

Files that would benefit most from gang terminology:

### High Priority (Most Visible):
- [ ] `fn_mrkUpdate.sqf` - Map marker labels
- [ ] `fn_markerChange.sqf` - Territory capture messages
- [ ] `fn_cityinfo.sqf` - City hover information
- [ ] `fn_commsMP.sqf` calls - Radio messages from Petros
- [ ] Mission task descriptions
- [ ] `fn_hqDialog.sqf` - HQ menu faction displays

### Medium Priority:
- [ ] Notification systems
- [ ] Commander menu texts
- [ ] Rebel menu texts
- [ ] Mission briefing generators
- [ ] Task completion messages
- [ ] Radio chatter during operations

### Low Priority:
- [ ] Debug messages (can stay military)
- [ ] Log messages (can stay military)
- [ ] Internal/code comments

---

## Testing Steps

1. Enable gang warfare mode in mission parameters
2. Create gang in dialog
3. Check map markers show gang terminology
4. Hover over cities/outposts - should show gang names
5. Listen to Petros radio messages - should use gang slang
6. Start missions - briefings should use gang terminology
7. Capture territory - messages should reflect gang control
8. Check commander menu - faction names should be gang-appropriate

---

## Notes

- The translation is AUTOMATIC - when gang mode is disabled, everything shows normal military terminology
- No need to duplicate code - just wrap terms in translation calls
- Faction templates stay the same - only display names change
- Players still use the actual weapons/vehicles from templates
- This is purely a cosmetic/narrative change for immersion
