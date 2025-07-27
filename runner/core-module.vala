// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.CoreModule : TypeModule {
    private string module_path;
    private string name;
    private string id;

    private Module module;
    private bool loaded;

    private HashTable<string, string> env_variables;

    private Type type;

    private delegate Type GetCoreTypeFunc ();

    public CoreModule (string core_path) throws CoreModuleError {
        assert (Module.supported ());

        var core_file = File.new_for_path (core_path);
        var parent = core_file.get_parent ();
        var basename = core_file.get_basename ();

        // Remove the ".highscore" suffix
        assert (basename.has_suffix (".highscore"));
        id = basename.substring (0, basename.length - 10);

        try {
            var keyfile = new KeyFile ();
            keyfile.load_from_file (core_path, NONE);
            var module_name = keyfile.get_string ("Highscore", "Module");
            module_path = parent.get_child (module_name).get_path ();
            name = keyfile.get_string ("Highscore", "Name");

            if (keyfile.has_group ("Environment")) {
                env_variables = new HashTable<string, string> (str_hash, str_equal);

                var keys = keyfile.get_keys ("Environment");

                foreach (var key in keys) {
                    var value = keyfile.get_string ("Environment", key).strip ();

                    env_variables[key] = value;
                }
            }
        }
        catch (Error e) {
            throw new CoreModuleError.INVALID_CORE_DESCRIPTOR ("Invalid core descriptor: %s", e.message);
        }

        loaded = false;
    }

    public Hs.Core get_core (Hs.Platform platform) throws CoreModuleError {
        if (!loaded) {
            // See https://github.com/bsnes-emu/bsnes/issues/254
            if (env_variables != null) {
                foreach (var key in env_variables.get_keys ()) {
                    var value = env_variables[key];

                    Environment.set_variable (key, value, true);

                    debug ("Set %s=%s for %s", key, value, name);
                }
            }

            if (!load ())
                throw new CoreModuleError.NOT_A_CORE ("Failed to load the core module: %s", Module.error ());
        }

        var object = Object.new (
            type,
            id: id,
            name: name,
            platform: platform
        );

        if (!(object is Hs.Core))
            throw new CoreModuleError.NOT_A_CORE ("Couldn’t create a new instance of core in “%s”", module_path);

        return object as Hs.Core;
    }

    public override bool load () {
        if (loaded)
            return true;

#if VALA_0_58
        try {
            module = new Module (module_path, ModuleFlags.LAZY);
        } catch (ModuleError e) {
            return false;
        }
#else
        module = Module.open (module_path, ModuleFlags.LAZY);
        if (module == null)
            return false;
#endif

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

private errordomain Highscore.CoreModuleError {
    INVALID_CORE_DESCRIPTOR,
    NOT_A_CORE,
}
