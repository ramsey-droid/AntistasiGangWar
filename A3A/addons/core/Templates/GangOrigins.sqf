/*
    Gang Origins System
    Defines weapon pools, vehicles, and characteristics for different gang types
    Used to customize rebel faction based on player's gang choice
*/

// Initialize gang origins hashmap
if (isNil "A3A_gangOrigins") then { A3A_gangOrigins = createHashMap };

///////////////////////////
//   STREET GANG
///////////////////////////
private _streetGang = createHashMapFromArray [
    ["name", "Street Gang"],
    ["description", "Born in the streets, hardened by survival. Limited resources but street-smart and ruthless."],
    ["startingMoney", 3000],
    ["startingHR", 15],
    
    // Weapons - cheap, civilian, improvised
    ["rifles", [
        "arifle_AKM_F",
        "arifle_AKS_F", 
        "SMG_05_F",
        "sgun_HunterShotgun_01_F",
        "sgun_HunterShotgun_01_sawedoff_F"
    ]],
    ["pistols", [
        "hgun_Pistol_heavy_01_F",
        "hgun_Pistol_heavy_02_F",
        "hgun_Rook40_F",
        "hgun_P07_F",
        "hgun_ACPC2_F"
    ]],
    ["SMGs", [
        "SMG_05_F",
        "SMG_02_F",
        "hgun_PDW2000_F"
    ]],
    ["MGLow", [
        "LMG_Mk200_F"
    ]],
    ["ATLaunchers", [
        "RPG32_F",
        "launch_RPG7_F"
    ]],
    ["sniperRifles", [
        "srifle_DMR_06_olive_F",
        "srifle_EBR_F"
    ]],
    
    // Vehicles - civilian only
    ["vehiclesBasic", [
        "C_Offroad_01_F",
        "C_Hatchback_01_F",
        "C_Hatchback_01_sport_F",
        "C_SUV_01_F"
    ]],
    ["vehiclesTrucks", [
        "C_Van_01_transport_F",
        "C_Van_01_box_F",
        "C_Van_02_transport_F"
    ]],
    ["vehiclesBikes", [
        "C_Quadbike_01_F"
    ]],
    ["vehiclesLightUnarmed", [
        "C_Offroad_01_F",
        "C_SUV_01_F"
    ]],
    ["vehiclesLightArmed", [
        "I_G_Offroad_01_armed_F"
    ]],
    
    // No heavy vehicles
    ["vehiclesAPCs", []],
    ["vehiclesTanks", []],
    ["vehiclesAA", []],
    ["vehiclesHelisLight", []],
    ["vehiclesHelisTransport", []],
    ["vehiclesHelisAttack", []],
    ["vehiclesPlanesCAS", []],
    ["vehiclesPlanesAA", []]
];

A3A_gangOrigins set ["StreetGang", _streetGang];

///////////////////////////
//   DRUG CARTEL
///////////////////////////
private _cartel = createHashMapFromArray [
    ["name", "Drug Cartel"],
    ["description", "Well-funded narcotics empire with military-grade weapons and modern equipment."],
    ["startingMoney", 15000],
    ["startingHR", 25],
    
    // Weapons - modern, well-maintained
    ["rifles", [
        "arifle_AK12_F",
        "arifle_AK12_GL_F",
        "arifle_SPAR_01_blk_F",
        "arifle_SPAR_01_GL_blk_F",
        "arifle_Katiba_F",
        "arifle_CTAR_blk_F"
    ]],
    ["pistols", [
        "hgun_Pistol_heavy_01_F",
        "hgun_P07_khk_F",
        "hgun_Rook40_F"
    ]],
    ["SMGs", [
        "SMG_01_F",
        "SMG_05_F",
        "SMG_02_F"
    ]],
    ["MGLow", [
        "LMG_03_F",
        "LMG_Mk200_F"
    ]],
    ["ATLaunchers", [
        "launch_RPG32_F",
        "launch_NLAW_F",
        "launch_RPG7_F"
    ]],
    ["sniperRifles", [
        "srifle_DMR_01_F",
        "srifle_DMR_06_olive_F",
        "srifle_LRR_F"
    ]],
    
    // Vehicles - better civilian vehicles, some light military
    ["vehiclesBasic", [
        "C_Offroad_02_unarmed_F",
        "C_SUV_01_F",
        "I_C_Offroad_02_unarmed_F"
    ]],
    ["vehiclesTrucks", [
        "I_C_Van_02_transport_F",
        "I_C_Van_02_vehicle_F",
        "C_Van_02_transport_F"
    ]],
    ["vehiclesBikes", [
        "C_Quadbike_01_F"
    ]],
    ["vehiclesLightUnarmed", [
        "C_Offroad_02_unarmed_F",
        "I_C_Offroad_02_unarmed_F"
    ]],
    ["vehiclesLightArmed", [
        "I_C_Offroad_02_LMG_F",
        "I_G_Offroad_01_armed_F",
        "I_C_Offroad_02_AT_F"
    ]],
    
    // Some armored vehicles available at high tier
    ["vehiclesAPCs", [
        "I_APC_Wheeled_03_cannon_F"
    ]],
    ["vehiclesTanks", []],
    ["vehiclesAA", []],
    ["vehiclesHelisLight", [
        "C_Heli_Light_01_civil_F"
    ]],
    ["vehiclesHelisTransport", [
        "I_Heli_light_03_unarmed_F"
    ]],
    ["vehiclesHelisAttack", []],
    ["vehiclesPlanesCAS", []],
    ["vehiclesPlanesAA", []]
];

A3A_gangOrigins set ["Cartel", _cartel];

///////////////////////////
//   MAFIA
///////////////////////////
private _mafia = createHashMapFromArray [
    ["name", "Mafia"],
    ["description", "Organized crime family with classic weapons and a code of honor. Quality over quantity."],
    ["startingMoney", 10000],
    ["startingHR", 20],
    
    // Weapons - classic, quality pieces
    ["rifles", [
        "arifle_Mk20_F",
        "arifle_Mk20_GL_F",
        "arifle_SDAR_F",
        "srifle_EBR_F"
    ]],
    ["pistols", [
        "hgun_Pistol_heavy_02_F",
        "hgun_Pistol_01_F",
        "hgun_ACPC2_F"
    ]],
    ["SMGs", [
        "SMG_02_F",
        "SMG_01_F",
        "hgun_PDW2000_F"
    ]],
    ["MGLow", [
        "LMG_Mk200_F",
        "LMG_03_F"
    ]],
    ["ATLaunchers", [
        "launch_NLAW_F",
        "launch_RPG7_F"
    ]],
    ["sniperRifles", [
        "srifle_EBR_F",
        "srifle_DMR_01_F",
        "srifle_GM6_F"
    ]],
    
    // Vehicles - luxury and discrete
    ["vehiclesBasic", [
        "C_SUV_01_F",
        "C_Offroad_01_F"
    ]],
    ["vehiclesTrucks", [
        "C_Van_01_transport_F",
        "C_Van_01_box_F"
    ]],
    ["vehiclesBikes", [
        "C_Quadbike_01_F"
    ]],
    ["vehiclesLightUnarmed", [
        "C_SUV_01_F"
    ]],
    ["vehiclesLightArmed", [
        "I_G_Offroad_01_armed_F"
    ]],
    
    ["vehiclesAPCs", []],
    ["vehiclesTanks", []],
    ["vehiclesAA", []],
    ["vehiclesHelisLight", []],
    ["vehiclesHelisTransport", []],
    ["vehiclesHelisAttack", []],
    ["vehiclesPlanesCAS", []],
    ["vehiclesPlanesAA", []]
];

A3A_gangOrigins set ["Mafia", _mafia];

///////////////////////////
//   BIKER CLUB
///////////////////////////
private _bikerClub = createHashMapFromArray [
    ["name", "Biker Club"],
    ["description", "Freedom-loving outlaws on two wheels. Prefer loud guns and loud bikes."],
    ["startingMoney", 5000],
    ["startingHR", 18],
    
    // Weapons - shotguns, hunting rifles, revolvers
    ["rifles", [
        "sgun_HunterShotgun_01_F",
        "sgun_HunterShotgun_01_sawedoff_F",
        "arifle_AKM_F",
        "arifle_AKS_F",
        "srifle_DMR_06_hunter_F"
    ]],
    ["pistols", [
        "hgun_Pistol_heavy_02_F",
        "hgun_ACPC2_F",
        "hgun_Pistol_heavy_01_F"
    ]],
    ["SMGs", [
        "SMG_05_F",
        "SMG_02_F"
    ]],
    ["MGLow", [
        "LMG_Mk200_F"
    ]],
    ["ATLaunchers", [
        "RPG32_F"
    ]],
    ["sniperRifles", [
        "srifle_DMR_06_hunter_F",
        "srifle_EBR_F"
    ]],
    
    // Vehicles - motorcycles and pickup trucks
    ["vehiclesBasic", [
        "C_Offroad_01_F",
        "C_Offroad_01_covered_F"
    ]],
    ["vehiclesTrucks", [
        "C_Van_01_transport_F",
        "I_C_Van_02_transport_F"
    ]],
    ["vehiclesBikes", [
        "C_Quadbike_01_F"
    ]],
    ["vehiclesLightUnarmed", [
        "C_Offroad_01_F"
    ]],
    ["vehiclesLightArmed", [
        "I_G_Offroad_01_armed_F"
    ]],
    
    ["vehiclesAPCs", []],
    ["vehiclesTanks", []],
    ["vehiclesAA", []],
    ["vehiclesHelisLight", []],
    ["vehiclesHelisTransport", []],
    ["vehiclesHelisAttack", []],
    ["vehiclesPlanesCAS", []],
    ["vehiclesPlanesAA", []]
];

A3A_gangOrigins set ["BikerClub", _bikerClub];

///////////////////////////
//   YAKUZA
///////////////////////////
private _yakuza = createHashMapFromArray [
    ["name", "Yakuza"],
    ["description", "Japanese organized crime syndicate. Disciplined, honorable, and deadly efficient."],
    ["startingMoney", 12000],
    ["startingHR", 22],
    
    // Weapons - Asian-style modern weapons
    ["rifles", [
        "arifle_Katiba_F",
        "arifle_Katiba_GL_F",
        "arifle_CTAR_blk_F",
        "arifle_AK12_F"
    ]],
    ["pistols", [
        "hgun_Rook40_F",
        "hgun_P07_F",
        "hgun_Pistol_01_F"
    ]],
    ["SMGs", [
        "SMG_01_F",
        "SMG_02_F",
        "hgun_PDW2000_F"
    ]],
    ["MGLow", [
        "LMG_03_F",
        "LMG_Zafir_F"
    ]],
    ["ATLaunchers", [
        "launch_RPG32_F",
        "launch_NLAW_F"
    ]],
    ["sniperRifles", [
        "srifle_DMR_01_F",
        "srifle_DMR_05_blk_F"
    ]],
    
    // Vehicles - modern Asian vehicles
    ["vehiclesBasic", [
        "C_Offroad_02_unarmed_F",
        "C_SUV_01_F",
        "C_Hatchback_01_F"
    ]],
    ["vehiclesTrucks", [
        "C_Van_02_transport_F",
        "C_Van_02_vehicle_F"
    ]],
    ["vehiclesBikes", [
        "C_Quadbike_01_F"
    ]],
    ["vehiclesLightUnarmed", [
        "C_Offroad_02_unarmed_F",
        "C_SUV_01_F"
    ]],
    ["vehiclesLightArmed", [
        "I_C_Offroad_02_LMG_F"
    ]],
    
    ["vehiclesAPCs", []],
    ["vehiclesTanks", []],
    ["vehiclesAA", []],
    ["vehiclesHelisLight", []],
    ["vehiclesHelisTransport", []],
    ["vehiclesHelisAttack", []],
    ["vehiclesPlanesCAS", []],
    ["vehiclesPlanesAA", []]
];

A3A_gangOrigins set ["Yakuza", _yakuza];

///////////////////////////
//   TRIAD
///////////////////////////
private _triad = createHashMapFromArray [
    ["name", "Triad"],
    ["description", "Chinese criminal organization with ancient traditions and modern firepower."],
    ["startingMoney", 12000],
    ["startingHR", 22],
    
    // Weapons - mixed Eastern weapons
    ["rifles", [
        "arifle_CTAR_blk_F",
        "arifle_CTAR_GL_blk_F",
        "arifle_Katiba_F",
        "arifle_AKM_F",
        "arifle_AK12_F"
    ]],
    ["pistols", [
        "hgun_Rook40_F",
        "hgun_P07_khk_F",
        "hgun_Pistol_heavy_01_F"
    ]],
    ["SMGs", [
        "SMG_01_F",
        "SMG_05_F",
        "SMG_02_F"
    ]],
    ["MGLow", [
        "LMG_Zafir_F",
        "LMG_03_F"
    ]],
    ["ATLaunchers", [
        "launch_RPG32_F",
        "launch_RPG7_F"
    ]],
    ["sniperRifles", [
        "srifle_DMR_05_blk_F",
        "srifle_DMR_01_F"
    ]],
    
    // Vehicles - Asian market vehicles
    ["vehiclesBasic", [
        "C_Offroad_02_unarmed_F",
        "C_Hatchback_01_F",
        "I_C_Offroad_02_unarmed_F"
    ]],
    ["vehiclesTrucks", [
        "C_Van_02_transport_F",
        "I_C_Van_02_transport_F"
    ]],
    ["vehiclesBikes", [
        "C_Quadbike_01_F"
    ]],
    ["vehiclesLightUnarmed", [
        "C_Offroad_02_unarmed_F",
        "I_C_Offroad_02_unarmed_F"
    ]],
    ["vehiclesLightArmed", [
        "I_C_Offroad_02_LMG_F",
        "I_G_Offroad_01_armed_F"
    ]],
    
    ["vehiclesAPCs", []],
    ["vehiclesTanks", []],
    ["vehiclesAA", []],
    ["vehiclesHelisLight", []],
    ["vehiclesHelisTransport", []],
    ["vehiclesHelisAttack", []],
    ["vehiclesPlanesCAS", []],
    ["vehiclesPlanesAA", []]
];

A3A_gangOrigins set ["Triad", _triad];

// Make available globally
publicVariable "A3A_gangOrigins";
