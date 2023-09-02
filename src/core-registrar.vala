// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.CoreRegistrar : TypeModule {
    public string name { get; private set; }
    public string[] copyright { get; private set; }
    public string license { get; private set; }
    private string module_path;
    private Module module;
    private bool loaded;

    private bool openmp_policy_hack;

    private Type type;
    private Hs.Platform[] platforms;

    private delegate Type GetCoreTypeFunc ();

    public CoreRegistrar (string core_filename) throws CoreError {
        assert (Module.supported ());

        try {
            var keyfile_path = Path.build_filename (
                Config.CORES_DIR,
                @"$core_filename.highscore"
            );

            var keyfile = new KeyFile ();
            keyfile.load_from_file (keyfile_path, KeyFileFlags.NONE);
            var module_name = keyfile.get_string ("Highscore", "Module");
            module_path = Path.build_filename (Config.CORES_DIR, module_name);
            name = keyfile.get_string ("Highscore", "Name");
            copyright = keyfile.get_string_list ("Highscore", "Copyright");
            license = keyfile.get_string ("Highscore", "License");
            var platform_names = keyfile.get_string_list ("Highscore", "Platforms");

            if (keyfile.has_group ("Hacks"))
                openmp_policy_hack = keyfile.get_boolean ("Hacks", "OpenMPPolicyHack");

            platforms = {};

            foreach (var platform_name in platform_names)
                platforms += Hs.Platform.get_from_name (platform_name);
        }
        catch (Error e) {
            throw new CoreError.INVALID_CORE_DESCRIPTOR ("Invalid core descriptor: %s", e.message);
        }

        loaded = false;
    }

    public Hs.Core get_core (Hs.Platform platform) throws CoreError {
        if (!loaded) {
            // See https://github.com/bsnes-emu/bsnes/issues/254
            if (openmp_policy_hack)
                Environment.set_variable ("OMP_WAIT_POLICY", "passive", true);

            load ();
        }

        var object = Object.new (
            type,
            name: name,
            platform: platform
        );

        if (!(object is Hs.Core))
            throw new CoreError.NOT_A_CORE ("Couldn’t create a new instance of core in “%s”.", module_path);

        return object as Hs.Core;
    }

    public Hs.Platform[] get_platforms () {
        return platforms;
    }

    public override bool load () {
        if (loaded)
            return true;

        module = Module.open (module_path, ModuleFlags.LAZY);
        if (module == null)
            return false;

        loaded = true;

        void* function;
        module.symbol ("hs_get_core_type", out function);
        if (function == null)
            return false;

        unowned GetCoreTypeFunc get_core_type = (GetCoreTypeFunc) function;

        type = get_core_type ();

        return true;
    }

    public static int compare (CoreRegistrar a, CoreRegistrar b) {
        return a.name.collate (b.name);
    }
}

private errordomain Highscore.CoreError {
    INVALID_CORE_DESCRIPTOR,
    NOT_A_CORE,
}
