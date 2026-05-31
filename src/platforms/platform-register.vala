// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PlatformRegister : Object {
    [Flags]
    public enum ListPlatformsFlags {
        DEFAULT = 0,
        INCLUDE_ADAPTERS
    }

    private static PlatformRegister instance;
    private HashTable<Hs.Platform, Platform> platforms;
    private HashTable<string, Platform> platforms_by_id;

    private PlatformRegister () {
    }

    construct {
        platforms = new HashTable<Hs.Platform, Platform> (direct_hash, direct_equal);
        platforms_by_id = new HashTable<string, Platform> (str_hash, str_equal);

        init_platforms ();
    }

    public static PlatformRegister get_instance () {
        if (instance == null)
            instance = new PlatformRegister ();

        return instance;
    }

    public void add_platform (Platform platform) {
        assert (!platforms.contains (platform.platform));
        assert (!platforms_by_id.contains (platform.id));

        platforms[platform.platform] = platform;
        platforms_by_id[platform.id] = platform;
    }

#if UI_PROCESS
    public List<Platform> get_all_platforms (Region? region, ListPlatformsFlags flags = DEFAULT) {
        var values = platforms.get_values ();

        var result = new List<Platform> ();
        foreach (var platform in values) {
            if (!(INCLUDE_ADAPTERS in flags) && platform.guest != null)
                continue;

            result.prepend (platform);
        }

        if (region != null)
            result.sort_with_data ((a, b) => Platform.compare_name (a, b, region));
        else
            result.sort (Platform.compare);

        return result;
    }
#endif

    public Platform? get_platform (Hs.Platform platform) {
        return platforms[platform];
    }

    public Platform? get_platform_by_id (string id) {
        return platforms_by_id[id];
    }

#if UI_PROCESS
    public List<Platform> list_platforms_for_mime_type (string mime) {
        var values = platforms.get_values ();
        var result = new List<Platform> ();

        foreach (var platform in values) {
            if (platform.guest != null)
                continue;

            var mime_types = platform.get_mime_types ();

            if (mime in mime_types)
                result.prepend (platform);
        }

        result.sort (Platform.compare);

        return result;
    }

    public Gee.TreeSet<string> list_mime_types () {
        var values = platforms.get_values ();
        var ret = new Gee.TreeSet<string> ();

        foreach (var platform in values) {
            var mime_types = platform.get_mime_types ();

            ret.add_all_array (mime_types);
        }

        return ret;
    }

    public List<ColorCorrectionPreference> list_color_correction_preferences () {
        var values = platforms.get_values ();
        var result = new List<ColorCorrectionPreference> ();

        foreach (var platform in values) {
            var prefs = platform.get_all_color_correction_preferences ();
            if (prefs == null)
                continue;

            foreach (var pref in prefs) {
                if (pref.platform == platform.platform)
                    result.prepend (pref);
            }
        }

        result.sort (ColorCorrectionPreference.compare);

        return result;
    }
#endif

    private void init_platforms () {
        add_platform (new Atari2600.Platform ());
        add_platform (new Atari7800.Platform ());
        add_platform (new AtariLynx.Platform ());
        add_platform (new Fds.Platform ());
        add_platform (new GameBoy.Platform ());
        add_platform (new GameBoyColor.Platform ());
        add_platform (new GameBoyAdvance.Platform ());
        add_platform (new GameGear.Platform ());
        add_platform (new MasterSystem.Platform ());
        add_platform (new MegaDrive.Platform ());
        add_platform (new MegaDrive32X.Platform ());
        add_platform (new MegaCd.Platform ());
        add_platform (new MegaCd32X.Platform ());
        add_platform (new NeoGeoPocket.Platform ());
        add_platform (new NeoGeoPocketColor.Platform ());
        add_platform (new Nes.Platform ());
        add_platform (new Nintendo64.Platform ());
        add_platform (new NintendoDs.Platform ());
        add_platform (new PcEngine.Platform ());
        add_platform (new PcEngineCd.Platform ());
        add_platform (new PlayStation.Platform ());
        add_platform (new SegaSaturn.Platform ());
        add_platform (new Sg1000.Platform ());
        add_platform (new SuperNes.Platform ());
        add_platform (new SuperGameBoy.Platform ());
        add_platform (new VirtualBoy.Platform ());
        add_platform (new WonderSwan.Platform ());
        add_platform (new WonderSwanColor.Platform ());

        // Register adapters for Super Game Boy

        var gb_platform = get_platform (GAME_BOY);
        var gbc_platform = get_platform (GAME_BOY_COLOR);
        var sgb_platform = get_platform (SUPER_GAME_BOY);

        gb_platform.add_adapter_platform (sgb_platform);
        gbc_platform.add_adapter_platform (sgb_platform);
    }
}
