/*
    Function: A3A_fnc_applyGangTemplate
    
    Description:
        Applies gang origin weapons and vehicles to the rebel faction template
    
    Parameters:
        None
    
    Returns:
        Nothing
*/

#include "..\..\script_component.hpp"

if (!isServer) exitWith {};

if (isNil "A3A_gangData" || {!(A3A_gangData get "enabled")}) exitWith {
    Info("Gang mode not enabled, skipping template application");
};

private _origin = A3A_gangData get "origin";
private _originData = A3A_gangOrigins get _origin;

if (isNil "_originData") exitWith {
    Error_1("Cannot apply gang template - invalid origin: %1", _origin);
};

Info_1("Applying gang template for origin: %1", _origin);

// Get rebel faction
private _rebFaction = A3A_faction_reb;

// Apply weapons
private _rifles = _originData getOrDefault ["rifles", []];
if (count _rifles > 0) then {
    _rebFaction set ["rifles", _rifles];
};

private _pistols = _originData getOrDefault ["pistols", []];
if (count _pistols > 0) then {
    _rebFaction set ["handguns", _pistols];
};

private _smgs = _originData getOrDefault ["SMGs", []];
if (count _smgs > 0) then {
    _rebFaction set ["SMGs", _smgs];
};

private _mgsLow = _originData getOrDefault ["MGLow", []];
if (count _mgsLow > 0) then {
    _rebFaction set ["machineGuns", _mgsLow];
};

private _atLaunchers = _originData getOrDefault ["ATLaunchers", []];
if (count _atLaunchers > 0) then {
    _rebFaction set ["ATLaunchers", _atLaunchers];
};

private _sniperRifles = _originData getOrDefault ["sniperRifles", []];
if (count _sniperRifles > 0) then {
    _rebFaction set ["marksmanRifles", _sniperRifles];
};

// Apply vehicles
private _vehiclesBasic = _originData getOrDefault ["vehiclesBasic", []];
if (count _vehiclesBasic > 0) then {
    _rebFaction set ["vehiclesBasic", _vehiclesBasic];
    _rebFaction set ["vehiclesLightUnarmed", _vehiclesBasic];
};

private _vehiclesTrucks = _originData getOrDefault ["vehiclesTrucks", []];
if (count _vehiclesTrucks > 0) then {
    _rebFaction set ["vehiclesTrucks", _vehiclesTrucks];
    _rebFaction set ["vehiclesCargoTrucks", _vehiclesTrucks];
};

private _vehiclesLightArmed = _originData getOrDefault ["vehiclesLightArmed", []];
if (count _vehiclesLightArmed > 0) then {
    _rebFaction set ["vehiclesLightArmed", _vehiclesLightArmed];
    _rebFaction set ["vehiclesMilitiaLightArmed", _vehiclesLightArmed];
};

private _vehiclesAPCs = _originData getOrDefault ["vehiclesAPCs", []];
_rebFaction set ["vehiclesAPCs", _vehiclesAPCs];

private _vehiclesTanks = _originData getOrDefault ["vehiclesTanks", []];
_rebFaction set ["vehiclesTanks", _vehiclesTanks];

// Clear aircraft for gang mode (fits with primal mode)
_rebFaction set ["vehiclesHelisLight", []];
_rebFaction set ["vehiclesHelisTransport", []];
_rebFaction set ["vehiclesHelisAttack", []];
_rebFaction set ["vehiclesPlanesCAS", []];
_rebFaction set ["vehiclesPlanesAA", []];

// Update faction name to gang name - THIS IS THE ONLY NAME CHANGE WE NEED
private _gangName = A3A_gangData get "name";
A3A_faction_reb set ["name", _gangName];
A3A_faction_reb set ["displayName", _gangName];

publicVariable "A3A_faction_reb";

Info_1("Gang template applied successfully: %1", _gangName);
