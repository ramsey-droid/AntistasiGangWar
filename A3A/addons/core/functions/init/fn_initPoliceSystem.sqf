/*
    Function: A3A_fnc_initPoliceSystem
    
    Description:
        Initializes the police response system for gang warfare mode.
        Makes rivals behave like police with dynamic responses to gang activity.
        Only runs when gang warfare mode is enabled.
    
    Execution: Server
    
    Returns: Nothing
*/

#include "..\..\script_component.hpp"

// Check if gang mode is enabled
private _gangMode = !(isNil "A3A_gangData") && {A3A_gangData getOrDefault ["enabled", false]};
if (!_gangMode) exitWith {};

Info("Initializing Police Response System for Gang Mode");

// Police response levels (wanted level style)
A3A_policeHeatLevel = 0; // 0-5 heat level
A3A_policeHeatDecayTime = time + 300; // Heat decays over time
A3A_lastPoliceResponse = 0;

publicVariable "A3A_policeHeatLevel";

// Police station markers (they don't own bases, but respond from certain areas)
A3A_policeStations = [];

// Use existing rival hideouts/cells as police stations, or outposts if available
private _potentialStations = (outposts + milbases) select {
    sidesX getVariable [_x, sideUnknown] != teamPlayer
};

// Select random locations to be "police stations" (3-6 based on map size)
private _stationCount = 3 + floor (sqrt (count _potentialStations));
_stationCount = _stationCount min (count _potentialStations);

for "_i" from 0 to (_stationCount - 1) do {
    if (count _potentialStations > 0) then {
        private _station = selectRandom _potentialStations;
        A3A_policeStations pushBack _station;
        _potentialStations = _potentialStations - [_station];
    };
};

publicVariable "A3A_policeStations";

Info_1("Police System: %1 police stations established", count A3A_policeStations);

// Start police response loop
[] spawn A3A_fnc_policeResponseLoop;

Info("Police Response System initialized");
