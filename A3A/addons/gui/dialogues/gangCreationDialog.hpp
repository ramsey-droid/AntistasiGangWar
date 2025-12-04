/*
    Gang Creation Dialog
    Allows players to customize their gang name, origin, and colors
*/

// Note: defines.hpp is already included via the main config.cpp
// GRID_W, GRID_H and other constants are available globally

#define DIALOG_W 80
#define DIALOG_H 50
#define DIALOG_X ((safezoneW - DIALOG_W * GRID_W) / 2 + safezoneX)
#define DIALOG_Y ((safezoneH - DIALOG_H * GRID_H) / 2 + safezoneY)

#define IDC_GANG_BACKGROUND 9000
#define IDC_GANG_TITLE 9001
#define IDC_GANG_NAME_LABEL 9002
#define IDC_GANG_NAME_EDIT 9003
#define IDC_GANG_ORIGIN_LABEL 9004
#define IDC_GANG_ORIGIN_COMBO 9005
#define IDC_GANG_DESCRIPTION 9006
#define IDC_GANG_COLOR1_LABEL 9007
#define IDC_GANG_COLOR1_COMBO 9008
#define IDC_GANG_COLOR2_LABEL 9009
#define IDC_GANG_COLOR2_COMBO 9010
#define IDC_GANG_CONFIRM_BTN 9011
#define IDC_GANG_CANCEL_BTN 9012
#define IDC_GANG_STATS 9013


class A3A_GangCreationDialog {
    idd = 9100;
    movingEnable = 0;
    
    class ControlsBackground {
        class Background: A3A_Background {
            idc = IDC_GANG_BACKGROUND;
            x = DIALOG_X;
            y = DIALOG_Y;
            w = DIALOG_W * GRID_W;
            h = DIALOG_H * GRID_H;
            colorBackground[] = {0, 0, 0, 0.8};
        };
        
        class Title: A3A_TitlebarText {
            idc = IDC_GANG_TITLE;
            text = "CREATE YOUR GANG";
            x = DIALOG_X;
            y = DIALOG_Y;
            w = DIALOG_W * GRID_W;
            h = 3 * GRID_H;
            colorBackground[] = {0.2, 0.2, 0.2, 1};
            style = ST_CENTER;
        };
    };
    
    class Controls {
        // Gang Name
        class GangNameLabel: A3A_Text {
            idc = IDC_GANG_NAME_LABEL;
            text = "Gang Name:";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 5 * GRID_H;
            w = 20 * GRID_W;
            h = 2 * GRID_H;
        };
        
        class GangNameEdit: A3A_Edit {
            idc = IDC_GANG_NAME_EDIT;
            text = "Los Santos Criminals";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 7 * GRID_H;
            w = 35 * GRID_W;
            h = 2.5 * GRID_H;
            maxChars = 40;
        };
        
        // Gang Origin
        class GangOriginLabel: A3A_Text {
            idc = IDC_GANG_ORIGIN_LABEL;
            text = "Gang Origin:";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 11 * GRID_H;
            w = 20 * GRID_W;
            h = 2 * GRID_H;
        };
        
        class GangOriginCombo: A3A_ComboBox {
            idc = IDC_GANG_ORIGIN_COMBO;
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 13 * GRID_H;
            w = 35 * GRID_W;
            h = 2.5 * GRID_H;
            onLBSelChanged = "_this call A3A_fnc_gangOriginChanged";
        };
        
        // Gang Description
        class GangDescription: A3A_StructuredText {
            idc = IDC_GANG_DESCRIPTION;
            text = "";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 17 * GRID_H;
            w = 76 * GRID_W;
            h = 8 * GRID_H;
            colorBackground[] = {0.15, 0.15, 0.15, 1};
        };
        
        // Gang Stats
        class GangStats: A3A_StructuredText {
            idc = IDC_GANG_STATS;
            text = "";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 26 * GRID_H;
            w = 76 * GRID_W;
            h = 6 * GRID_H;
            colorBackground[] = {0.1, 0.1, 0.1, 1};
        };
        
        // Primary Color
        class GangColor1Label: A3A_Text {
            idc = IDC_GANG_COLOR1_LABEL;
            text = "Primary Color:";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 34 * GRID_H;
            w = 20 * GRID_W;
            h = 2 * GRID_H;
        };
        
        class GangColor1Combo: A3A_ComboBox {
            idc = IDC_GANG_COLOR1_COMBO;
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 36 * GRID_H;
            w = 20 * GRID_W;
            h = 2.5 * GRID_H;
        };
        
        // Secondary Color
        class GangColor2Label: A3A_Text {
            idc = IDC_GANG_COLOR2_LABEL;
            text = "Secondary Color:";
            x = DIALOG_X + 25 * GRID_W;
            y = DIALOG_Y + 34 * GRID_H;
            w = 20 * GRID_W;
            h = 2 * GRID_H;
        };
        
        class GangColor2Combo: A3A_ComboBox {
            idc = IDC_GANG_COLOR2_COMBO;
            x = DIALOG_X + 25 * GRID_W;
            y = DIALOG_Y + 36 * GRID_H;
            w = 20 * GRID_W;
            h = 2.5 * GRID_H;
        };
        
        // Confirm Button
        class ConfirmButton: A3A_Button {
            idc = IDC_GANG_CONFIRM_BTN;
            text = "CREATE GANG";
            x = DIALOG_X + 2 * GRID_W;
            y = DIALOG_Y + 44 * GRID_H;
            w = 25 * GRID_W;
            h = 4 * GRID_H;
            colorBackground[] = {0, 0.5, 0, 1};
            colorBackgroundActive[] = {0, 0.7, 0, 1};
            action = "[] call A3A_fnc_confirmGangCreation; closeDialog 0;";
        };
        
        // Cancel Button
        class CancelButton: A3A_Button {
            idc = IDC_GANG_CANCEL_BTN;
            text = "CANCEL";
            x = DIALOG_X + 53 * GRID_W;
            y = DIALOG_Y + 44 * GRID_H;
            w = 25 * GRID_W;
            h = 4 * GRID_H;
            colorBackground[] = {0.5, 0, 0, 1};
            colorBackgroundActive[] = {0.7, 0, 0, 1};
            action = "closeDialog 0;";
        };
    };
};
