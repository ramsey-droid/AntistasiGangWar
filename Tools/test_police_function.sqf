/*
Test script to verify A3A_fnc_triggerPoliceResponse is loaded
Run this in debug console after mission loads to verify function registration

Usage: execVM "test_police_function.sqf" in debug console
*/

// Check if function exists
if (isNil "A3A_fnc_triggerPoliceResponse") then {
    systemChat "ERROR: A3A_fnc_triggerPoliceResponse is NOT defined!";
    diag_log "ERROR: A3A_fnc_triggerPoliceResponse is NOT defined!";
} else {
    systemChat "SUCCESS: A3A_fnc_triggerPoliceResponse is defined!";
    diag_log "SUCCESS: A3A_fnc_triggerPoliceResponse is defined!";
    
    // Show function code (first line to verify it's the right one)
    private _code = str A3A_fnc_triggerPoliceResponse;
    private _preview = _code select [0, 100];
    systemChat format ["Function preview: %1", _preview];
    diag_log format ["Function code preview: %1", _preview];
};

// Check other related functions
private _functions = [
    "A3A_fnc_policeResponse",
    "A3A_fnc_addPoliceAggression",
    "A3A_fnc_initTownCache"
];

{
    if (isNil _x) then {
        systemChat format ["ERROR: %1 is NOT defined!", _x];
        diag_log format ["ERROR: %1 is NOT defined!", _x];
    } else {
        systemChat format ["OK: %1 is defined", _x];
    };
} forEach _functions;

systemChat "Function check complete - see systemChat and RPT log";
