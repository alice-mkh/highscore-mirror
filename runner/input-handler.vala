// This file is part of Highscore. License: GPL-3.0+.

public abstract class Highscore.InputHandler : Object {
    public Hs.Core core { get; construct; }
    public SharedInputBuffer buffer { get; construct; }

    protected bool get_input_data (void* data) {
        buffer.lock ();

        if (!buffer.get_invalidated ()) {
            buffer.unlock ();
            return false;
        }

        Posix.memcpy (
            data,
            buffer.get_input_data (),
            get_input_data_size (core.platform)
        );

        buffer.unlock ();

        return true;
    }

    public abstract void poll_input ();

    private static Type get_type_for_platform (Hs.Platform platform) {
        switch (platform) {
            case GAME_BOY:
                return typeof (GameBoyInputHandler);
            case GAME_BOY_ADVANCE:
                return typeof (GameBoyAdvanceInputHandler);
            case GAME_GEAR:
                return typeof (GameGearInputHandler);
            case MASTER_SYSTEM:
                return typeof (MasterSystemInputHandler);
            case NEO_GEO_POCKET:
                return typeof (NeoGeoPocketInputHandler);
            case FAMICOM_DISK_SYSTEM:
            case NES:
                return typeof (NesInputHandler);
            case NINTENDO_64:
                return typeof (Nintendo64InputHandler);
            case PC_ENGINE:
            case PC_ENGINE_CD:
                return typeof (PcEngineInputHandler);
            case SG1000:
                return typeof (Sg1000InputHandler);
            case SUPER_NES:
                return typeof (SuperNesInputHandler);
            case VIRTUAL_BOY:
                return typeof (VirtualBoyInputHandler);
            case WONDERSWAN:
                return typeof (WonderSwanInputHandler);
            case UNKNOWN:
                assert_not_reached ();
        }

        assert_not_reached ();
    }

    public static InputHandler create (Hs.Core core, SharedInputBuffer buffer) {
        var type = get_type_for_platform (core.platform);

        return Object.new (
            type,
            core: core,
            buffer: buffer,
            null
        ) as InputHandler;
    }
}
