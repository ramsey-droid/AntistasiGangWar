/*
    Function: A3A_fnc_initGangColors
    
    Description:
        Gang colors are now handled through flag selection in setup dialog
        This function is deprecated but kept for compatibility
    
    Parameters:
        None
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

// Gang colors now come from flag selection in setup dialog - no additional processing needed
private _color2 = A3A_gangData get "color2";

Info_2("Applying gang colors: Primary=%1, Secondary=%2", _color1, _color2);

// Store for future use
A3A_gangPrimaryColor = _color1;
A3A_gangSecondaryColor = _color2;

// Apply to player markers if possible
if (!isNil "teamPlayer") then {
    // This would need to be integrated with marker creation functions
    // For now, just store the colors
    teamPlayer setVariable ["gangColor1", _color1, true];
    teamPlayer setVariable ["gangColor2", _color2, true];
};
