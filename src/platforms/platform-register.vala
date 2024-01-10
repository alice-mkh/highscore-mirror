    // This file is part of Highscore. License: GPL-3.0+.

private class Highscore.PlatformRegister : Object {
    private static PlatformRegister instance;
    private HashTable<string, Platform> platforms;

    private PlatformRegister () {
        platforms = new HashTable<string, Platform> (str_hash, str_equal);

        init_platforms ();
    }

    public static PlatformRegister get_register () {
        if (instance == null)
            instance = new PlatformRegister ();

        return instance;
    }

    public void add_platform (Platform platform) {
        assert (!platforms.contains (platform.prefix));

        platforms[platform.prefix] = platform;
    }

    public List<Platform> get_all_platforms () {
        var values = platforms.get_values ();

        var result = new List<Platform> ();
        foreach (var platform in values)
            result.prepend (platform);

        result.sort (Platform.compare);

        return result;
    }

    public Platform? get_platform (string prefix) {
        return platforms[prefix];
    }

    public List<Platform> list_platforms_for_mime_type (string mime) {
        var values = platforms.get_values ();
        var result = new List<Platform> ();

        foreach (var platform in values) {
            var mime_types = platform.get_mime_types ();

            if (mime in mime_types)
                result.prepend (platform);
        }

        result.sort (Platform.compare);

        return result;
    }

    public string[] list_mime_types () {
        var values = platforms.get_values ();
        var ret = new Gee.TreeSet<string> ();

        foreach (var platform in values) {
            var mime_types = platform.get_mime_types ();

            ret.add_all_array (mime_types);
        }

        return ret.to_array ();
    }

    private void init_platforms () {
        var platform = new Platform (
            ATARI_2600,
            _("Atari 2600"),
            "application/x-atari-2600-rom",
            "atari-2600"
        );
        platform.controls_type = typeof (Atari2600.Controls);
        platform.runner_delegate_type = typeof (Atari2600.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            ATARI_7800,
            _("Atari 7800"),
            "application/x-atari-7800-rom",
            "atari-7800"
        );
        platform.controls_type = typeof (Atari7800.Controls);
        platform.runner_delegate_type = typeof (Atari7800.RunnerDelegate);
        add_platform (platform);

        platform = new Platform.with_mime_types (
            GAME_BOY,
            _("Game Boy"),
            { "application/x-gameboy-rom", "application/x-gameboy-color-rom" },
            "game-boy"
        );
        platform.controls_type = typeof (GameBoy.Controls);
        platform.parser_type = typeof (GameBoy.Parser);
        platform.runner_delegate_type = typeof (GameBoy.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            GAME_BOY_ADVANCE,
            _("Game Boy Advance"),
            "application/x-gba-rom",
            "game-boy-advance"
        );
        platform.controls_type = typeof (GameBoyAdvance.Controls);
        add_platform (platform);

        platform = new Platform (
            GAME_GEAR,
            _("Game Gear"),
            "application/x-gamegear-rom",
            "game-gear"
        );
        platform.controls_type = typeof (GameGear.Controls);
        add_platform (platform);

        platform = new Platform (
            MASTER_SYSTEM,
            /* translators: also known as "Sega Mark III" in eastern Asia */
            _("Master System"),
            "application/x-sms-rom",
            "master-system"
        );
        platform.controls_type = typeof (MasterSystem.Controls);
        platform.runner_delegate_type = typeof (MasterSystem.RunnerDelegate);
        add_platform (platform);

        platform = new Platform.with_mime_types (
            NEO_GEO_POCKET,
            _("Neo Geo Pocket"),
            {
                "application/x-neo-geo-pocket-rom",
                "application/x-neo-geo-pocket-color-rom"
            },
            "neo-geo-pocket"
        );
        platform.controls_type = typeof (NeoGeoPocket.Controls);
        add_platform (platform);

        platform = new Platform (
            NES,
            /* translators: known as "Famicom" in eastern Asia */
            _("Nintendo Entertainment System"),
            "application/x-nes-rom",
            "nes"
        );
        platform.controls_type = typeof (Nes.Controls);
        platform.runner_delegate_type = typeof (Nes.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            NINTENDO_64,
            _("Nintendo 64"),
            "application/x-n64-rom",
            "nintendo-64"
        );
        platform.controls_type = typeof (Nintendo64.Controls);
        platform.runner_delegate_type = typeof (Nintendo64.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            NINTENDO_DS,
            _("Nintendo DS"),
            "application/x-nintendo-ds-rom",
            "nintendo-ds"
        );
        platform.controls_type = typeof (NintendoDs.Controls);
        platform.parser_type = typeof (NintendoDs.Parser);
        platform.runner_delegate_type = typeof (NintendoDs.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            PC_ENGINE,
            /* translators: known as "PC Engine" in eastern Asia and France */
            _("TurboGrafx-16"),
            "application/x-pc-engine-rom",
            "pc-engine"
        );
        platform.controls_type = typeof (PcEngine.Controls);
        platform.runner_delegate_type = typeof (PcEngine.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            SG1000,
            _("SG-1000"),
            "application/x-sg1000-rom",
            "sg-1000"
        );
        platform.controls_type = typeof (Sg1000.Controls);
        platform.runner_delegate_type = typeof (Sg1000.RunnerDelegate);
        add_platform (platform);

        platform = new Platform (
            SUPER_NES,
            /* translators: known as "Super Famicom" in eastern Asia */
            _("Super Nintendo Entertainment System"),
            "application/vnd.nintendo.snes.rom",
            "snes"
        );
        platform.controls_type = typeof (SuperNes.Controls);
        add_platform (platform);

        platform = new Platform (
            VIRTUAL_BOY,
            _("Virtual Boy"),
            "application/x-virtual-boy-rom",
            "virtual-boy"
        );
        platform.controls_type = typeof (VirtualBoy.Controls);
        platform.parser_type = typeof (VirtualBoy.Parser);
        platform.runner_delegate_type = typeof (VirtualBoy.RunnerDelegate);
        add_platform (platform);

        platform = new Platform.with_mime_types (
            WONDERSWAN,
            _("WonderSwan"),
            {
                "application/x-wonderswan-rom",
                "application/x-wonderswan-color-rom",
            },
            "wonderswan"
        );
        platform.controls_type = typeof (WonderSwan.Controls);
        platform.runner_delegate_type = typeof (WonderSwan.RunnerDelegate);
        add_platform (platform);

        // Set up add-on platforms

        platform = new Platform (
            FAMICOM_DISK_SYSTEM,
            /* translators: only released in eastern Asia */
            _("Famicom Disk System"),
            "application/x-fds-disk",
            "fds"
        );
        platform.runner_delegate_type = typeof (Fds.RunnerDelegate);
        platform.parent = get_platform ("nes");
        add_platform (platform);

        platform = new Platform (
            PC_ENGINE_CD,
            /* translators: known as "CD-ROM²" in eastern Asia and France */
            _("TurboGrafx-CD"),
            "application/x-cue",
            "pc-engine-cd"
        );
        platform.parser_type = typeof (PcEngineCd.Parser);
        platform.runner_delegate_type = typeof (PcEngineCd.RunnerDelegate);
        platform.parent = get_platform ("pc-engine");
        add_platform (platform);
    }
}
