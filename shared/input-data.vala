// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore {
    public struct GameBoyInputData {
        bool buttons[Hs.GAME_BOY_N_BUTTONS];
    }

    public struct GameBoyAdvanceInputData {
        bool buttons[Hs.GAME_BOY_ADVANCE_N_BUTTONS];
    }

    public struct GameGearInputData {
        bool buttons[Hs.GAME_GEAR_N_BUTTONS];
    }

    public struct MasterSystemInputData {
        bool buttons[Hs.MASTER_SYSTEM_N_BUTTONS * Hs.MASTER_SYSTEM_MAX_PLAYERS];
        bool pause_button;

        public uint get_button_index (uint player, Hs.MasterSystemButton button) {
            return player * Hs.MASTER_SYSTEM_N_BUTTONS + button;
        }
    }

    public struct Nintendo64InputData {
        bool buttons[Hs.NINTENDO_64_N_BUTTONS * Hs.NINTENDO_64_MAX_PLAYERS];
        double control_stick_x[Hs.NINTENDO_64_MAX_PLAYERS];
        double control_stick_y[Hs.NINTENDO_64_MAX_PLAYERS];

        public uint get_button_index (uint player, Hs.Nintendo64Button button) {
            return player * Hs.NINTENDO_64_N_BUTTONS + button;
        }
    }

    public struct NeoGeoPocketInputData {
        bool buttons[Hs.NEO_GEO_POCKET_N_BUTTONS];
    }

    public struct NesInputData {
        bool buttons[Hs.NES_N_BUTTONS * Hs.NES_MAX_PLAYERS];
        Hs.NesMicLevel mic_level;

        bool zapper_pressed;
        double zapper_x;
        double zapper_y;

        public uint get_button_index (uint player, Hs.NesButton button) {
            return player * Hs.NES_N_BUTTONS + button;
        }
    }

    public struct PcEngineInputData {
        bool buttons[Hs.PC_ENGINE_N_BUTTONS * Hs.PC_ENGINE_MAX_PLAYERS];
        Hs.PcEnginePadMode pad_modes[Hs.PC_ENGINE_MAX_PLAYERS];

        public uint get_button_index (uint player, Hs.PcEngineButton button) {
            return player * Hs.PC_ENGINE_N_BUTTONS + button;
        }
    }

    public struct Sg1000InputData {
        bool buttons[Hs.SG1000_N_BUTTONS * Hs.SG1000_MAX_PLAYERS];
        bool pause_button;

        public uint get_button_index (uint player, Hs.Sg1000Button button) {
            return player * Hs.SG1000_N_BUTTONS + button;
        }
    }

    public struct SuperNesInputData {
        bool buttons[Hs.SUPER_NES_N_BUTTONS * Hs.SUPER_NES_MAX_PLAYERS];

        public uint get_button_index (uint player, Hs.SuperNesButton button) {
            return player * Hs.SUPER_NES_N_BUTTONS + button;
        }
    }

    public struct VirtualBoyInputData {
        bool buttons[Hs.VIRTUAL_BOY_N_BUTTONS];
    }

    public struct WonderSwanInputData {
        bool buttons[Hs.WONDERSWAN_N_BUTTONS];
    }

    public size_t get_input_data_size (Hs.Platform platform) {
        switch (platform) {
            case GAME_BOY:
                return sizeof (GameBoyInputData);
            case GAME_BOY_ADVANCE:
                return sizeof (GameBoyAdvanceInputData);
            case GAME_GEAR:
                return sizeof (GameGearInputData);
            case MASTER_SYSTEM:
                return sizeof (MasterSystemInputData);
            case NEO_GEO_POCKET:
                return sizeof (NeoGeoPocketInputData);
            case FAMICOM_DISK_SYSTEM:
            case NES:
                return sizeof (NesInputData);
            case NINTENDO_64:
                return sizeof (Nintendo64InputData);
            case PC_ENGINE:
            case PC_ENGINE_CD:
                return sizeof (PcEngineInputData);
            case SG1000:
                return sizeof (Sg1000InputData);
            case SUPER_NES:
                return sizeof (SuperNesInputData);
            case VIRTUAL_BOY:
                return sizeof (VirtualBoyInputData);
            case WONDERSWAN:
                return sizeof (WonderSwanInputData);
            case UNKNOWN:
                return 0;
        }

        assert_not_reached ();
    }
}
