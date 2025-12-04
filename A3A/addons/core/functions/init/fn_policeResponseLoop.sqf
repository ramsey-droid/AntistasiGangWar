/*
    Function: A3A_fnc_policeResponseLoop
    
    Description:
        Main loop for police response system. Monitors gang activity and
        spawns police responses based on heat level.
        
        Heat Level System:
        0 - No heat: Routine patrols only
        1 - Low heat: Increased patrols
        2 - Medium heat: Patrol cars respond to incidents
        3 - High heat: SWAT teams deployed
        4 - Very high heat: Helicopters and roadblocks
        5 - Maximum heat: Full police assault (like rivals attacks)
    
    Execution: Server, spawned
*/

#include "..\..\script_component.hpp"

private _checkInterval = 60; // Check every minute

while {true} do {
    sleep _checkInterval;
    
    // Skip if gang mode disabled or rivals defeated
    if (areRivalsDefeated) then { continue };
    private _gangMode = !(isNil "A3A_gangData") && {A3A_gangData getOrDefault ["enabled", false]};
    if (!_gangMode) then { continue };
    
    // Heat decay over time
    if (time > A3A_policeHeatDecayTime) then {
        if (A3A_policeHeatLevel > 0) then {
            A3A_policeHeatLevel = (A3A_policeHeatLevel - 1) max 0;
            publicVariable "A3A_policeHeatLevel";
            
            private _heatMsg = call {
                if (A3A_policeHeatLevel == 0) exitWith { "Police heat has cooled off. Stay low." };
                if (A3A_policeHeatLevel == 1) exitWith { "Police presence reduced." };
                "Police are still looking for us."
            };
            
            [petros, "questioning", _heatMsg] remoteExec ["A3A_fnc_commsMP", 0];
        };
        A3A_policeHeatDecayTime = time + 300; // Next decay in 5 minutes
    };
    
    // Check for active gang members near police stations
    private _players = call A3A_fnc_playableUnits;
    private _nearPolice = false;
    
    {
        private _station = _x;
        private _stationPos = getMarkerPos _station;
        {
            if (_x distance2D _stationPos < 300) then {
                _nearPolice = true;
            };
        } forEach _players;
    } forEach A3A_policeStations;
    
    // Spawn police responses based on heat level
    call {
        // Level 0: Routine patrols only (handled by rivals system)
        if (A3A_policeHeatLevel == 0) exitWith {};
        
        // Level 1: Increased patrols
        if (A3A_policeHeatLevel == 1) exitWith {
            if (random 100 < 30 && time - A3A_lastPoliceResponse > 180) then {
                [] spawn A3A_fnc_spawnPolicePatrol;
                A3A_lastPoliceResponse = time;
            };
        };
        
        // Level 2: Active search and patrol cars
        if (A3A_policeHeatLevel == 2) exitWith {
            if (random 100 < 50 && time - A3A_lastPoliceResponse > 120) then {
                [] spawn A3A_fnc_spawnPoliceResponse;
                A3A_lastPoliceResponse = time;
            };
        };
        
        // Level 3: SWAT teams
        if (A3A_policeHeatLevel == 3) exitWith {
            if (random 100 < 70 && time - A3A_lastPoliceResponse > 90) then {
                [] spawn A3A_fnc_spawnPoliceSWAT;
                A3A_lastPoliceResponse = time;
            };
        };
        
        // Level 4: Helicopters and roadblocks
        if (A3A_policeHeatLevel == 4) exitWith {
            if (random 100 < 80 && time - A3A_lastPoliceResponse > 60) then {
                [] spawn A3A_fnc_spawnPoliceHelicopter;
                A3A_lastPoliceResponse = time;
            };
        };
        
        // Level 5: Full assault (use existing rivals attack system)
        if (A3A_policeHeatLevel >= 5) exitWith {
            if (time - A3A_lastPoliceResponse > 300) then {
                Info("Maximum police heat - triggering assault");
                // Use existing rivals encounter system
                [] call SCRT_fnc_rivals_selectAndExecuteEvent;
                A3A_lastPoliceResponse = time;
            };
        };
    };
};
