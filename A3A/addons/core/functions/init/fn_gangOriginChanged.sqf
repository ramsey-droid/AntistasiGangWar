/*
    Function: A3A_fnc_gangOriginChanged
    
    Description:
        Updates the gang description when origin is changed
    
    Parameters:
        _this select 0: Control (combo box)
        _this select 1: Selected index
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

if (!hasInterface) exitWith {};

private _display = findDisplay 9100;
if (isNull _display) exitWith {};

private _originCombo = _display displayCtrl 9005;
private _selectedIndex = lbCurSel _originCombo;
private _selectedOrigin = _originCombo lbData _selectedIndex;

private _originData = A3A_gangOrigins get _selectedOrigin;
if (isNil "_originData") exitWith { Error_1("Invalid origin selected: %1", _selectedOrigin) };

// Update description
private _descriptionCtrl = _display displayCtrl 9006;
private _description = format [
    "<t size='1.1' color='#FFD700'>%1</t><br/><br/><t size='0.95'>%2</t>",
    _originData get "name",
    _originData get "description"
];
_descriptionCtrl ctrlSetStructuredText parseText _description;

// Update stats
private _statsCtrl = _display displayCtrl 9013;
private _stats = format [
    "<t size='1' color='#00FF00'>Starting Resources:</t><br/>" +
    "<t size='0.9'>Money: <t color='#FFD700'>$%1</t></t><br/>" +
    "<t size='0.9'>Manpower: <t color='#00FFFF'>%2</t></t><br/>" +
    "<t size='0.9'>Primary Weapons: <t color='#FFA500'>%3 types</t></t><br/>" +
    "<t size='0.9'>Vehicles: <t color='#FFA500'>%4 types</t></t>",
    _originData get "startingMoney",
    _originData get "startingHR",
    count (_originData get "rifles"),
    count (_originData get "vehiclesBasic")
];
_statsCtrl ctrlSetStructuredText parseText _stats;
