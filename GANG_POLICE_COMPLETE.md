# Gang Warfare - Police System Overview

## What It Does

The police system transforms the **Rivals faction** into a **dynamic law enforcement agency** that responds to your gang's criminal activity. Instead of having static hideouts that you attack, police respond to **YOU** based on what you do.

## Core Concept: Heat System

Like GTA's wanted stars, the system tracks your gang's **heat level** (0-5):

### Heat Level Progression

**Level 0: Clean**
- No police attention
- Only routine patrols (handled by existing rivals system)
- Safe to operate

**Level 1: Noticed** 🌟
- Police are investigating reports
- Increased patrol frequency
- 30% chance of patrol spawn every 3 minutes

**Level 2: Wanted** 🌟🌟
- Active search underway
- 2-3 patrol cars hunting your gang
- 50% chance of response every 2 minutes
- Police use light armed vehicles

**Level 3: Dangerous** 🌟🌟🌟
- SWAT teams deployed
- APCs and heavy units
- 70% chance of SWAT spawn every 90 seconds
- Aggressive pursuit

**Level 4: Most Wanted** 🌟🌟🌟🌟
- Police helicopters in the air (unless primal mode)
- Roadblocks being set up
- 80% chance of helicopter every minute
- If primal mode: Extra SWAT teams instead

**Level 5: Public Enemy #1** 🌟🌟🌟🌟🌟
- Full police assault
- Uses existing rivals encounter system
- All available police forces mobilized
- Triggers every 5 minutes until heat drops

## How to Gain Heat

The system monitors these activities:

### Low Heat (+1)
- Destroying enemy vehicles
- Winning small skirmishes
- Taking resources/factories
- Minor territory disputes

### Medium Heat (+2)
- Capturing outposts
- Completing missions
- Destroying convoys
- Large firefights in cities

### High Heat (+3)
- Capturing military bases
- Attacking police/rival gang HQs
- Major incidents with civilian casualties
- Destroying multiple high-value targets

## Heat Decay

- **Automatic decay**: Heat drops by 1 level every 5 minutes of quiet activity
- **No instant reset**: You must lay low to reduce heat
- **Timer reset**: New criminal activity resets the decay timer

## Police Response Behavior

### Level 1-2: Patrol Response
- Police spawn from nearest police station
- Drive patrol cars to your last known location
- Search in 400-800m radius
- Stay for 15-20 minutes then despawn

### Level 3: SWAT Response
- Heavier units with better equipment
- Use APCs if faction has them
- Actively hunt gang members
- More aggressive AI behavior
- Stay for 30 minutes

### Level 4: Air/Heavy Response
- **Primal mode OFF**: Police helicopters circle overhead
- **Primal mode ON**: Additional SWAT teams on ground
- Helicopters patrol for 20 minutes
- Can spot and track gang members from above

### Level 5: Maximum Response
- Equivalent to a rivals attack/encounter
- Uses full rivals system capabilities
- Can include mortars, heavy vehicles, coordinated assaults
- Repeats every 5 minutes until heat drops

## Police Stations

- **No permanent bases**: Police don't own territory like occupiers/invaders
- **Response points**: 3-6 police stations selected from available outposts/milbases
- **Dynamic spawning**: Police spawn from nearest station to incident
- **Not attackable**: Stations are spawn points, not capture objectives

## Integration with Existing Systems

### Faction Template System
- Police use the **Rivals faction** template
- Same units, vehicles, and loadouts as rivals
- Terminology changes to "Police" in gang mode
- No code duplication - leverages existing system

### Rivals System
- Police heat system **replaces** rivals hideout/cell system
- No hideouts to attack in gang mode
- **Police respond to you** instead of vice versa
- Rivals encounters still work at heat level 5

### Primal Mode
- Auto-enabled in gang warfare
- No helicopters at level 4 (extra SWAT instead)
- Keeps gang warfare grounded and period-appropriate
- Police get additional ground units to compensate

## Example Scenario

1. **Start clean**: Your gang captures a resource point
   - Heat +1 (now level 1)
   - Message: "Police are investigating."

2. **Continue operations**: Capture an outpost
   - Heat +2 (now level 3)
   - Message: "SWAT teams are being deployed!"
   - Within 90 seconds: SWAT team in APC spawns and hunts you

3. **Big score**: Destroy a convoy and capture a military base
   - Heat +3 (now level 5 - maxed out)
   - Message: "MAXIMUM HEAT! Police are coming in force!"
   - Full police assault begins

4. **Lay low**: Hide at your HQ for 15 minutes
   - Heat decays: 5 → 4 → 3 (every 5 minutes)
   - Message: "Police presence reduced."
   - After 25 minutes: Heat = 0, you're clear again

## Technical Implementation

### Files Created
- `fn_initPoliceSystem.sqf` - Initialize police stations and heat tracking
- `fn_policeResponseLoop.sqf` - Main loop checking heat and spawning responses
- `fn_raisePoliceHeat.sqf` - Add heat when gang commits crimes
- `fn_spawnPolicePatrol.sqf` - Level 1-2 patrol cars
- `fn_spawnPoliceResponse.sqf` - Level 2 active search
- `fn_spawnPoliceSWAT.sqf` - Level 3 SWAT teams
- `fn_spawnPoliceHelicopter.sqf` - Level 4 air support

### Global Variables
- `A3A_policeHeatLevel` - Current heat (0-5)
- `A3A_policeHeatDecayTime` - When next decay happens
- `A3A_lastPoliceResponse` - Cooldown timer
- `A3A_policeStations` - Array of police station markers

### Integration Points
Add to existing code:
- **Territory capture**: `fn_markerChange.sqf`
- **Mission completion**: Mission success handlers
- **Vehicle kills**: `fn_vehKilledOrCaptured.sqf`
- **Convoy destruction**: Convoy mission handlers

## Advantages Over Static Rivals

### Traditional Rivals System
- ❌ Fixed hideouts you attack
- ❌ Players choose when to engage
- ❌ Predictable spawn locations
- ❌ Doesn't respond to player actions

### Police Heat System
- ✅ Police respond to your actions
- ✅ Escalating difficulty
- ✅ Unpredictable spawn timing/location
- ✅ Rewards smart play (lay low to reduce heat)
- ✅ Punishes reckless behavior
- ✅ Dynamic and reactive
- ✅ Fits gang warfare theme perfectly

## Balancing

### Too Easy?
- Increase spawn frequency at each level
- Add more police stations (more spawn points)
- Reduce heat decay rate
- Lower heat thresholds for major actions

### Too Hard?
- Reduce spawn frequency
- Fewer police stations (longer response time)
- Faster heat decay
- Higher heat thresholds for minor actions
- Add safe houses where heat decays faster

## Future Enhancements

Possible additions:
- **Bribes**: Pay money to reduce heat
- **Safe houses**: Special locations with faster heat decay
- **Wanted posters**: Visual indicator of heat level
- **Police radio chatter**: Immersive communications
- **Roadblocks**: Physical blockades at high heat
- **Pursuit AI**: Police chase fleeing gang members
- **Informants**: Civilians report gang activity
- **APB system**: Police share gang member locations
