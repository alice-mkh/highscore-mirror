// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.CoreRegisterIterator {
    private CoreRegister core_register;
    private CoreRegistrar? cores_registrar;
    private FileEnumerator enumerator;

    internal CoreRegisterIterator (CoreRegister core_register) {
        this.core_register = core_register;
        enumerator = null;
    }

    public new CoreRegistrar? get () {
        return cores_registrar;
    }

    public bool next () {
        try {
            var directory = File.new_for_path (Config.CORES_DIR);
            if (enumerator == null)
                enumerator = directory.enumerate_children (FileAttribute.STANDARD_NAME, 0);

            FileInfo info;
            while ((info = enumerator.next_file ()) != null) {
                var name = info.get_name ();
                if (!name.has_suffix (".highscore"))
                    continue;

                // Remove the ".highscore" suffix
                name = name.substring (0, name.length - 10);

                cores_registrar = core_register.get_core_registrar (name);

                return true;
            }
        }
        catch (Error e) {
            debug (e.message);
        }

        cores_registrar = null;

        return false;
    }
}
