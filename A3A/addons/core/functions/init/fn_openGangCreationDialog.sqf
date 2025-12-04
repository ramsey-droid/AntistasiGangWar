/*
    Function: A3A_fnc_openGangCreationDialog
    
    Description:
        Opens the gang creation dialog
    
    Parameters:
        None
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

if (!hasInterface) exitWith {};

createDialog "A3A_GangCreationDialog";

private _display = findDisplay 9100;
if (isNull _display) exitWith { Error("Failed to create gang dialog") };

// Populate gang origins
private _originCombo = _display displayCtrl 9005;
lbClear _originCombo;

private _origins = ["StreetGang", "Cartel", "Mafia", "BikerClub", "Yakuza", "Triad"];
{
    private _originData = A3A_gangOrigins get _x;
    private _index = _originCombo lbAdd (_originData get "name");
    _originCombo lbSetData [_index, _x];
} forEach _origins;

_originCombo lbSetCurSel 0;

// Populate colors
private _colors = [
    ["Red", "ColorRed"],
    ["Blue", "ColorBlue"],
    ["Green", "ColorGreen"],
    ["Yellow", "ColorYellow"],
    ["Orange", "ColorOrange"],
    ["Purple", "ColorPink"],
    ["Black", "ColorBlack"],
    ["White", "ColorWhite"],
    ["Grey", "ColorGrey"],
    ["Brown", "ColorBrown"]
];

private _color1Combo = _display displayCtrl 9008;
private _color2Combo = _display displayCtrl 9010;
lbClear _color1Combo;
lbClear _color2Combo;

{
    private _index1 = _color1Combo lbAdd (_x select 0);
    _color1Combo lbSetData [_index1, _x select 1];
    
    private _index2 = _color2Combo lbAdd (_x select 0);
    _color2Combo lbSetData [_index2, _x select 1];
} forEach _colors;

_color1Combo lbSetCurSel 0; // Red
_color2Combo lbSetCurSel 6; // Black

// Update description
[] call A3A_fnc_gangOriginChanged;
