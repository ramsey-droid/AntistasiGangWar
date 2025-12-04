/*
    Function: A3A_fnc_initGangSystem
    
    Description:
        Initializes the gang warfare system
    
    Parameters:
        None
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

if (!isServer) exitWith {};

// Initialize gang data storage
if (isNil "A3A_gangData") then {
    A3A_gangData = createHashMapFromArray [
        ["name", "The Syndicate"],
        ["origin", "StreetGang"],
        ["color1", "ColorRed"],
        ["color2", "ColorBlack"],
        ["enabled", false]
    ];
    publicVariable "A3A_gangData";
};

// Load gang origins
call compile preprocessFileLineNumbers "A3A\addons\core\Templates\GangOrigins.sqf";

Info("Gang System Initialized");
