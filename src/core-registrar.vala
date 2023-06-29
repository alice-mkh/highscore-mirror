// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.CoreRegistrar : TypeModule {
    public string name { get; private set; }
    public string[] authors { get; private set; }
    public string license { get; private set; }

    private string module_path;
    private Module module;
    private bool loaded;

    private Type type;
    private Hs.Core? core;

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
            authors = keyfile.get_string_list ("Highscore", "Authors");
            license = keyfile.get_string ("Highscore", "License");
        }
        catch (Error e) {
            throw new CoreError.INVALID_CORE_DESCRIPTOR ("Invalid core descriptor: %s", e.message);
        }

        loaded = false;
    }

    public Hs.Core get_core () throws CoreError {
        if (core == null)
            core = init_core ();

        return core;
    }

    private Hs.Core init_core () throws CoreError {
        if (!loaded)
            load ();

        var object = Object.new (type);
        if (object == null)
            throw new CoreError.NOT_A_CORE ("Couldn’t create a new instance of core in “%s”.", module_path);

        var core = object as Hs.Core;
        if (core == null)
            throw new CoreError.NOT_A_CORE ("Couldn’t create a new instance of core in “%s”.", module_path);

        return core;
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
}

private errordomain Highscore.CoreError {
    INVALID_CORE_DESCRIPTOR,
    NOT_A_CORE,
}

