// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.CoreModule : TypeModule {
    private Hs.CoreDescriptor descriptor;
    private File dir;
    private Module module;
    private bool loaded;

    private Type type;

    private delegate Type GetCoreTypeFunc ();

    public CoreModule (string core_path) throws CoreModuleError {
        assert (Module.supported ());

        var core_file = File.new_for_path (core_path);
        descriptor = new Hs.CoreDescriptor (core_file);
        dir = core_file.get_parent ();

        try {
            descriptor.parse ();
        } catch (Error e) {
            throw new CoreModuleError.INVALID_CORE_DESCRIPTOR ("Invalid core descriptor: %s", e.message);
        }

        loaded = false;
    }

    public Hs.Core get_core (Hs.Platform platform) throws CoreModuleError {
        if (!loaded) {
            foreach (var variable in descriptor.environment) {
                var parts = variable.split ("=", 2);

                assert (parts.length == 2);

                Environment.set_variable (parts[0], parts[1], true);
                debug ("Set %s=%s for %s", parts[0], parts[1], descriptor.name);
            }

            if (unlikely (!load ())) {
                throw new CoreModuleError.NOT_A_CORE (
                    "Failed to load the core module: %s", Module.error ()
                );
            }
        }

        var object = Object.new (type, descriptor: descriptor, platform: platform);

        if (unlikely (!(object is Hs.Core))) {
            throw new CoreModuleError.NOT_A_CORE (
                "Couldn’t create a new instance of the “%s” core", descriptor.id
            );
        }

        return object as Hs.Core;
    }

    public override bool load () {
        if (loaded)
            return true;

        var module_path = Path.build_filename (
            dir.peek_path (), descriptor.module
        );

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
        if (unlikely (function == null))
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
