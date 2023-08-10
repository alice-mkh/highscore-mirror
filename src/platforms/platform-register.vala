    // This file is part of Highscore. License: GPL-3.0+.

private class Highscore.PlatformRegister : Object {
    private static PlatformRegister instance;
    private HashTable<Hs.Platform, Platform> platforms;

    private PlatformRegister () {
        platforms = new HashTable<Hs.Platform, Platform> (direct_hash, direct_equal);

        init_platforms ();
    }

    public static PlatformRegister get_register () {
        if (instance == null)
            instance = new PlatformRegister ();

        return instance;
    }

    public void add_platform (Platform platform) {
        var hs_platform = platform.platform;

        assert (!platforms.contains (hs_platform));

        platforms[hs_platform] = platform;
    }

    public List<Platform> get_all_platforms () {
        var values = platforms.get_values ();

        var result = new List<Platform> ();
        foreach (var platform in values)
            result.prepend (platform);

        result.sort (Platform.compare);

        return result;
    }

    public Platform? get_platform (Hs.Platform hs_platform) {
        return platforms[hs_platform];
    }

    private void init_platforms () {
        var platform = new Platform (
            FAMICOM_DISK_SYSTEM,
            /* translators: only released in eastern Asia */
            _("Famicom Disk System"),
            "application/x-fds-disk",
            "fds"
        );
        add_platform (platform);

        platform = new Platform (
            GAME_BOY,
            _("Game Boy"),
            "application/x-gameboy-rom",
            "game-boy"
        );
        platform.input_handler_type = typeof (GameBoyInputHandler);
        add_platform (platform);

        platform = new Platform (
            GAME_BOY_COLOR,
            _("Game Boy Color"),
            "application/x-gameboy-color-rom",
            "game-boy-color"
        );
        add_platform (platform);

        platform = new Platform (
            GAME_BOY_ADVANCE,
            _("Game Boy Advance"),
            "application/x-gba-rom",
            "game-boy-advance"
        );
        platform.input_handler_type = typeof (GameBoyAdvanceInputHandler);
        add_platform (platform);

        platform = new Platform (
            GAME_GEAR,
            _("Game Gear"),
            "application/x-gamegear-rom",
            "game-gear"
        );
        platform.input_handler_type = typeof (GameGearInputHandler);
        add_platform (platform);

        platform = new Platform (
            MASTER_SYSTEM,
            /* translators: also known as "Sega Mark III" in eastern Asia */
            _("Master System"),
            "application/x-sms-rom",
            "master-system"
        );
        platform.input_handler_type = typeof (MasterSystemInputHandler);
        add_platform (platform);

        platform = new Platform (
            NES,
            /* translators: known as "Famicom" in eastern Asia */
            _("Nintendo Entertainment System"),
            "application/x-nes-rom",
            "nes"
        );
        platform.input_handler_type = typeof (NesInputHandler);
        add_platform (platform);

        platform = new Platform (
            SG1000,
            _("SG-1000"),
            "application/x-sg1000-rom",
            "sg-1000"
        );
        platform.input_handler_type = typeof (Sg1000InputHandler);
        add_platform (platform);
    }
}
