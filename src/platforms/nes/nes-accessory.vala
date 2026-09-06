// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.Nes.Accessory {
    NONE,
    FOUR_PLAYERS,
    ZAPPER,
    BANDAI_HYPERSHOT,
    POWERPAD,
    FAMILY_TRAINER,
    ARKANOID,
    KONAMI_HYPERSHOT,
    PACHINKO,
    EXCITING_BOXING,
    MAHJONG,
    PARTY_TAP,
    OEKA_KIDS_TABLET,
    BARCODE_BATTLER,
    MIRACLE_PIANO,
    TAP_TAP_MAT,
    TOP_RIDER,
    THREE_D_SYSTEM,
    DOREMIKKO_KEYBOARD,
    ROB,
    FAMILY_BASIC_KEYBOARD,
    SUBOR_KEYBOARD,
    SUBOR_KEYBOARD_MOUSE,
    POWER_GLOVE,
    HORI_TRACK,
    CRAZY_CLIMBER,
    POWERPAD_ZAPPER;

    public string to_string () {
        switch (this) {
            case NONE:
                return "none";
            case FOUR_PLAYERS:
                return "4-players";
            case ZAPPER:
                return "zapper";
            case BANDAI_HYPERSHOT:
                return "bandai-hypershot";
            case POWERPAD:
                return "powerpad";
            case FAMILY_TRAINER:
                return "family-trainer";
            case ARKANOID:
                return "arkanoid";
            case KONAMI_HYPERSHOT:
                return "konami-hypershot";
            case PACHINKO:
                return "pachinko";
            case EXCITING_BOXING:
                return "exciting-boxing";
            case MAHJONG:
                return "mahjong";
            case PARTY_TAP:
                return "party-tap";
            case OEKA_KIDS_TABLET:
                return "oeka-kids-tablet";
            case BARCODE_BATTLER:
                return "barcode-battler";
            case MIRACLE_PIANO:
                return "miracle-piano";
            case TAP_TAP_MAT:
                return "tap-tap-mat";
            case TOP_RIDER:
                return "top-rider";
            case THREE_D_SYSTEM:
                return "3d-system";
            case DOREMIKKO_KEYBOARD:
                return "doremikko-keyboard";
            case ROB:
                return "rob";
            case FAMILY_BASIC_KEYBOARD:
                return "family-basic-keyboard";
            case SUBOR_KEYBOARD:
                return "subor-keyboard";
            case SUBOR_KEYBOARD_MOUSE:
                return "subor-keyboard-mouse";
            case POWER_GLOVE:
                return "power-glove";
            case HORI_TRACK:
                return "hori-track";
            case CRAZY_CLIMBER:
                return "crazy-climber";
            case POWERPAD_ZAPPER:
                return "powerpad-zapper";
            default:
                assert_not_reached ();
        }
    }

    public static Accessory? from_string (string str) {
        if (str == "none")
            return NONE;
        if (str == "4-players")
            return FOUR_PLAYERS;
        if (str == "zapper")
            return ZAPPER;
        if (str == "bandai-hypershot")
            return BANDAI_HYPERSHOT;
        if (str == "powerpad" || str == "family-fun-fitness")
            return POWERPAD;
        if (str == "family-trainer")
            return FAMILY_TRAINER;
        if (str == "arkanoid")
            return ARKANOID;
        if (str == "konami-hypershot")
            return KONAMI_HYPERSHOT;
        if (str == "pachinko")
            return PACHINKO;
        if (str == "exciting-boxing")
            return EXCITING_BOXING;
        if (str == "mahjong")
            return MAHJONG;
        if (str == "party-tap")
            return PARTY_TAP;
        if (str == "oeka-kids-tablet")
            return OEKA_KIDS_TABLET;
        if (str == "barcode-battler")
            return BARCODE_BATTLER;
        if (str == "miracle-piano")
            return MIRACLE_PIANO;
        if (str == "tap-tap-mat")
            return TAP_TAP_MAT;
        if (str == "top-rider")
            return TOP_RIDER;
        if (str == "3d-system")
            return THREE_D_SYSTEM;
        if (str == "doremikko-keyboard")
            return DOREMIKKO_KEYBOARD;
        if (str == "rob")
            return ROB;
        if (str == "family-basic-keyboard")
            return FAMILY_BASIC_KEYBOARD;
        if (str == "subor-keyboard")
            return SUBOR_KEYBOARD;
        if (str == "subor-keyboard-mouse")
            return SUBOR_KEYBOARD_MOUSE;
        if (str == "power-glove")
            return POWER_GLOVE;
        if (str == "hori-track")
            return HORI_TRACK;
        if (str == "crazy-climber")
            return CRAZY_CLIMBER;
        if (str == "powerpad-zapper")
            return POWERPAD_ZAPPER;

        return null;
    }

    // Reference: https://www.nesdev.org/wiki/NES_2.0#Default_Expansion_Device
    public static Accessory from_expansion_device (uint8 expansion) {
        switch (expansion) {
            case 0x02:
            case 0x03:
                return FOUR_PLAYERS;
            case 0x07:
            case 0x08:
            case 0x09:
            case 0x49:
                return ZAPPER;
            case 0x0A:
                return BANDAI_HYPERSHOT;
            case 0x0B:
            case 0x0C:
                return POWERPAD;
            case 0x0D:
            case 0x0E:
                return FAMILY_TRAINER;
            case 0x0F:
            case 0x10:
            case 0x11:
            case 0x4A:
                return ARKANOID;
            case 0x12:
                return KONAMI_HYPERSHOT;
            case 0x13:
                return PACHINKO;
            case 0x14:
                return EXCITING_BOXING;
            case 0x15:
                return MAHJONG;
            case 0x16:
                return PARTY_TAP;
            case 0x17:
                return OEKA_KIDS_TABLET;
            case 0x18:
                return BARCODE_BATTLER;
            case 0x19:
                return MIRACLE_PIANO;
            case 0x1A:
                return TAP_TAP_MAT;
            case 0x1B:
                return TOP_RIDER;
            case 0x1D:
                return THREE_D_SYSTEM;
            case 0x1E:
                return DOREMIKKO_KEYBOARD;
            case 0x1F:
            case 0x2E:
                return ROB;
            case 0x23:
                return FAMILY_BASIC_KEYBOARD;
            case 0x26:
                return SUBOR_KEYBOARD;
            case 0x27:
            case 0x28:
            case 0x36:
                return SUBOR_KEYBOARD_MOUSE;
            default:
                return NONE;
        }
    }
}
