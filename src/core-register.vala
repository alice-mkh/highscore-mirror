// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.CoreRegister : Object {
    private static CoreRegister instance;
    private HashTable<string, CoreRegistrar> core_registrars;

    private CoreRegister () {
        core_registrars = new HashTable<string, CoreRegistrar> (str_hash, str_equal);
    }

    public static CoreRegister get_register () {
        if (instance == null)
            instance = new CoreRegister ();

        return instance;
    }

    public CoreRegisterIterator iterator () {
        return new CoreRegisterIterator (this);
    }

    public CoreRegistrar get_core_registrar (string descriptor_filename) throws Error {
        if (core_registrars.contains (descriptor_filename))
            return core_registrars[descriptor_filename];

        var registrar = new CoreRegistrar (descriptor_filename);
        core_registrars[descriptor_filename] = registrar;

        return registrar;
    }
}
