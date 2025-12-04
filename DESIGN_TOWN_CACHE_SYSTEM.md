# Gang Warfare: Town Cache System Design

## Concept
Towns are controlled by destroying enemy caches/stashes rather than just having more units present. Similar to Mike Force, where you hunt down and destroy supply caches to capture territory.

## Current System
- `fn_zoneCheck.sqf`: Towns flip when attackers have 3x defenders
- Automatic flip based on unit presence
- No objectives to complete

## Proposed Cache System

### Cache Types (Box Types)
1. **Weapon Cache** (`Box_FIA_Support_F` or gang-specific ammobox)
   - Contains weapons, ammo, explosives
   - Primary objective for town control
   
2. **Drug Stash** (new item - could be suitcase/bag models)
   - Contains drugs/contraband
   - Secondary objective (bonus rewards)
   
3. **Money Cache** (could be briefcase models)
   - Contains gang cash reserves
   - Secondary objective (bonus money)

### Cache Spawning

**When a town is controlled by a gang:**
- Spawn 2-4 weapon caches in buildings around town
- Optionally spawn 1-2 drug stashes
- Optionally spawn 1 money cache
- Cache count based on town size (more for cities, less for villages)

**Cache Placement:**
- Random buildings within town marker radius
- Upper floors preferred (make players search)
- Not in same building as garrison units
- Marked with subtle hints (crate visible through window, guards nearby)

### Capture Mechanics

**To capture a town, players must:**
1. Destroy ALL weapon caches (required)
2. Reduce defender count below threshold (50% of garrison)
3. Have at least 1 friendly unit in town

**When weapon cache is destroyed:**
- Add task update: "X/Y caches destroyed"
- Spawn defenders to investigate (small patrol)
- Increase police aggression slightly
- Reward: Cash per cache destroyed

**When all caches destroyed + defenders reduced:**
- Town automatically flips to player control
- Mission success notification
- Major cash reward
- Gang prestige/reputation increase

**Optional Secondary Objectives:**
- Drug stashes: Destroy for bonus cash + intel
- Money caches: Recover (don't destroy) for huge cash bonus
- Can be looted before destroying weapon caches

### Cache Destruction Methods

**Players can:**
- Use explosives (satchel charges, C4)
- Shoot cache until it explodes
- Use vehicle weapons
- Call in support strikes

**Each cache should:**
- Have health pool (takes multiple shots to destroy)
- Explode dramatically when destroyed
- Alert nearby enemies
- Give XP/money reward

### Integration with Current System

**Modify `fn_zoneCheck.sqf`:**
```sqf
// OLD: if (_enemy1UnitCount > 3 * _defenderUnitCount) then flip
// NEW: Check cache status first

_cachesDestroyed = missionNamespace getVariable [format ["%1_cachesDestroyed", _marker], false];

if (_cachesDestroyed && (_enemy1UnitCount > _defenderUnitCount * 0.5)) then {
    // Caches destroyed AND defenders weakened = capture!
    [_winner,_marker] remoteExec ["A3A_fnc_markerChange",2];
};
```

**New Functions Needed:**
1. `fn_spawnTownCaches.sqf` - Create caches when gang controls town
2. `fn_initCacheEventHandler.sqf` - Handle cache damage/destruction
3. `fn_onCacheDestroyed.sqf` - Process cache destruction effects
4. `fn_checkCachesRemaining.sqf` - Count remaining caches for task updates

### Cache Variables (per town)

**Stored on marker:**
- `_marker_cacheObjects` - Array of cache objects
- `_marker_cachesTotal` - Total caches spawned
- `_marker_cachesDestroyed` - Number destroyed
- `_marker_cachePositions` - Building positions of caches

**Example:**
```sqf
sidesX setVariable ["town_5_cacheObjects", [cache1, cache2, cache3], true];
sidesX setVariable ["town_5_cachesTotal", 3, true];
sidesX setVariable ["town_5_cachesDestroyed", 0, true];
```

### Rewards

**Per Cache Destroyed:**
- Easy town: 300 cash per player
- Difficult town: 500 cash per player
- Boss cut: 200/350

**Town Capture Completion:**
- Easy: 1000 cash per player (all caches bonus)
- Difficult: 2000 cash per player
- Boss cut: 700/1400

**Drug Stash Destroyed:**
- 400 cash per player
- +5 police aggression

**Money Cache Recovered:**
- 800 cash per player
- Must carry to extraction/HQ

### UI/Feedback

**Task Description:**
```
"Destroy the [Gang Name]'s weapon caches in [Town Name] to take control of the territory.
Caches Destroyed: 0/3
Defenders Remaining: ~15 units"
```

**Notifications:**
- "Cache destroyed! 2 remaining"
- "All caches destroyed - eliminate remaining defenders to capture"
- "Bonus: Drug stash found!"
- "[Town Name] is now under your control!"

### Balance Considerations

**Pros:**
- More engaging than just "have more dudes"
- Creates clear objectives
- Rewards exploration and tactics
- Prevents cheesy captures (hiding in bush with squad)

**Cons:**
- More complex to implement
- Could be tedious if too many caches
- Need to balance cache count vs town size

**Suggested Cache Counts:**
- Villages (small): 2 weapon caches
- Towns (medium): 3 weapon caches
- Cities (large): 4-5 weapon caches

### Police Response Integration

**Cache destruction should trigger police:**
- Each cache: +10 police aggression
- Large explosion attracts police patrols
- If multiple caches destroyed quickly, spawn SWAT response
- Police will try to retake town if left undefended

### Future Enhancements

1. **Intelligence System:**
   - Talk to civilians to reveal cache locations
   - Interrogate captured enemies for intel
   - Use drones to scout buildings

2. **Cache Variety:**
   - Some caches booby-trapped
   - Some require key/code to access
   - Some in vehicles/garages

3. **Defense Missions:**
   - Enemy gangs try to destroy YOUR caches
   - Must defend your controlled towns
   - Spawn caches in your towns to strengthen them

4. **Dynamic Spawning:**
   - Caches respawn over time if town retaken
   - Different cache positions each time
   - Gangs move caches if discovered

## Implementation Priority

**Phase 1 (MVP):**
- [x] Town cache spawning (3 caches per town)
- [x] Cache destruction detection
- [x] Modified capture logic (caches + defenders)
- [x] Basic rewards

**Phase 2 (Polish):**
- [ ] Drug/money stash variants
- [ ] Task UI updates
- [ ] Police response integration
- [ ] Balance tuning

**Phase 3 (Advanced):**
- [ ] Intel system
- [ ] Defensive caches for player towns
- [ ] Cache respawning
- [ ] Variety (traps, keys, etc)
