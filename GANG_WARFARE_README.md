# Gang Warfare Mode for Antistasi Ultimate

## Overview
Gang Warfare Mode transforms Antistasi into a street-level turf war between criminal organizations. Instead of military insurgency, you lead a gang fighting for control of neighborhoods, running illicit operations, and building a criminal empire.

## Features

### Gang Origins
Choose from 6 distinct gang types, each with unique weapons, vehicles, and starting resources:

**Street Gang**
- **Theme**: Born in the streets, hardened by survival
- **Weapons**: Cheap AKs, shotguns, pistols, civilian SMGs
- **Vehicles**: Civilian cars, vans, hatchbacks
- **Starting Resources**: $3,000 / 15 HR
- **Playstyle**: Scrappy underdog with limited resources

**Drug Cartel**
- **Theme**: Well-funded narcotics empire
- **Weapons**: Modern AKs, tactical rifles, quality firearms
- **Vehicles**: Better civilian vehicles, some light military
- **Starting Resources**: $15,000 / 25 HR
- **Playstyle**: Well-equipped professional criminals

**Mafia**
- **Theme**: Organized crime family with code of honor
- **Weapons**: Classic weapons, quality pieces
- **Vehicles**: Luxury sedans, discrete vans
- **Starting Resources**: $10,000 / 20 HR
- **Playstyle**: Quality over quantity, sophisticated operations

**Biker Club**
- **Theme**: Freedom-loving outlaws on wheels
- **Weapons**: Shotguns, hunting rifles, revolvers
- **Vehicles**: Motorcycles, pickup trucks
- **Starting Resources**: $5,000 / 18 HR
- **Playstyle**: Mobile hit-and-run tactics

**Yakuza**
- **Theme**: Japanese organized crime syndicate
- **Weapons**: Asian-style modern weapons
- **Vehicles**: Modern Asian vehicles
- **Starting Resources**: $12,000 / 22 HR
- **Playstyle**: Disciplined, efficient operations

**Triad**
- **Theme**: Chinese criminal organization
- **Weapons**: Mixed Eastern weapons
- **Vehicles**: Asian market vehicles
- **Starting Resources**: $12,000 / 22 HR
- **Playstyle**: Ancient traditions, modern firepower

### Gang Customization
- **Gang Name**: Create your own unique gang name
- **Gang Colors**: Choose primary and secondary colors for your gang
- **Origin-Based Arsenal**: Each origin has distinct weapon pools
- **Custom Progression**: Different starting resources based on origin

### Gang Terminology
When Gang Mode is enabled, military terminology is replaced with street slang:
- HQ → Hideout
- Outpost → Stash House
- Soldier → Gang Member
- Squad → Crew
- Commander → Boss
- Mission → Job
- Territory → Turf
- And many more!

### Gameplay Changes
- **No Aircraft**: Gang mode automatically enables Primal Mode (no helicopters/jets)
- **Civilian Focus**: Emphasis on civilian vehicles and weapons
- **Turf Control**: Cities become neighborhoods to control
- **Ground Combat**: Focus on street-level combat and vehicle warfare

## How to Use

### Setup
1. Enable **Gang Warfare Mode** in mission parameters
2. Start the mission as commander
3. Gang Creation Dialog will appear automatically
4. Enter your gang name (3+ characters)
5. Select your gang origin
6. Choose your gang colors
7. Click "CREATE GANG"

### Integration with Existing Features
- Works with all standard Antistasi missions
- Compatible with Primal Mode (auto-enabled)
- Uses existing faction template system
- No conflicts with other mods

### For Developers

**Files Created:**
- `A3A/addons/core/Templates/GangOrigins.sqf` - Gang origin definitions
- `A3A/addons/gui/dialogues/gangCreationDialog.hpp` - UI dialog
- `A3A/addons/core/functions/init/fn_initGangSystem.sqf` - Initialization
- `A3A/addons/core/functions/init/fn_openGangCreationDialog.sqf` - Dialog opener
- `A3A/addons/core/functions/init/fn_gangOriginChanged.sqf` - UI update handler
- `A3A/addons/core/functions/init/fn_confirmGangCreation.sqf` - Confirmation handler
- `A3A/addons/core/functions/init/fn_applyGangSettings.sqf` - Server-side application
- `A3A/addons/core/functions/init/fn_applyGangTemplate.sqf` - Template application
- `A3A/addons/core/functions/init/fn_checkGangMode.sqf` - Mode checker
- `A3A/addons/core/functions/Base/fn_getGangTerm.sqf` - Terminology translator
- `A3A/addons/core/functions/Base/fn_initGangColors.sqf` - Color system

**Adding New Gang Origins:**
Edit `GangOrigins.sqf` and add a new hashmap with:
- name, description
- startingMoney, startingHR
- rifles, pistols, SMGs, MGLow, ATLaunchers, sniperRifles
- vehiclesBasic, vehiclesTrucks, vehiclesLightArmed, etc.

**Integration Points:**
- Parameter in `Params.hpp`: `gangWarfareMode`
- Global variable: `A3A_gangData` (hashmap)
- Global variable: `A3A_gangOrigins` (hashmap)
- Rebel faction modified via `A3A_faction_reb`

## Future Enhancements
Potential additions for gang warfare mode:
- Gang-specific missions (drug runs, protection rackets, drive-bys)
- Territory graffiti system
- Gang reputation system
- Rival gang AI behaviors
- Custom gang uniforms/skins
- Street racing side missions
- Black market trading system

## Credits
Created for Antistasi Ultimate
Gang Warfare Mode - Transforming insurgency into organized crime

## Compatibility
- Requires: Antistasi Ultimate (unstable branch)
- Works with: Primal Mode (auto-enabled)
- Compatible with: All vanilla and modded factions
- No additional mods required

Enjoy building your criminal empire!
