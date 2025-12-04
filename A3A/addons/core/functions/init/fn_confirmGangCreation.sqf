/*
    Function: A3A_fnc_confirmGangCreation
    
    Description:
        Confirms gang creation and applies settings
    
    Parameters:
        None
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

if (!hasInterface) exitWith {};

private _display = findDisplay 9100;
if (isNull _display) exitWith {};

// Get gang name
private _nameEdit = _display displayCtrl 9003;
private _gangName = ctrlText _nameEdit;

if (_gangName == "" || count _gangName < 3) exitWith {
    hint "Gang name must be at least 3 characters!";
};

// Get selected origin
private _originCombo = _display displayCtrl 9005;
private _selectedIndex = lbCurSel _originCombo;
private _selectedOrigin = _originCombo lbData _selectedIndex;

// Get colors
private _color1Combo = _display displayCtrl 9008;
private _color1Index = lbCurSel _color1Combo;
private _color1 = _color1Combo lbData _color1Index;

private _color2Combo = _display displayCtrl 9010;
private _color2Index = lbCurSel _color2Combo;
private _color2 = _color2Combo lbData _color2Index;

// Save gang data
A3A_gangData = createHashMapFromArray [
    ["name", _gangName],
    ["origin", _selectedOrigin],
    ["color1", _color1],
    ["color2", _color2],
    ["enabled", true]
];

// Send to server
[A3A_gangData] remoteExecCall ["A3A_fnc_applyGangSettings", 2];

// Notify player
private _originData = A3A_gangOrigins get _selectedOrigin;
hint format [
    "Gang Created!\n\nName: %1\nOrigin: %2\n\nLet the turf wars begin!",
    _gangName,
    _originData get "name"
];

Info_2("Gang created: %1 (%2)", _gangName, _selectedOrigin);
