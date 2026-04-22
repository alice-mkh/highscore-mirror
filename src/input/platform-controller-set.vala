// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformControllerSet : Object {
    public Hs.Platform platform { get; protected set; }
    public Game? game { get; construct; }
    public Region region { get; construct; }
    public uint n_players { get; protected set; default = 1; }

    public string default_controller { get; protected set; }
    public PlatformController? global_controller { get; protected set; }

    private HashTable<string, PlatformController> controllers;

    construct {
        controllers = new HashTable<string, PlatformController> (str_hash, str_equal);
    }

    protected void add_controller (PlatformController controller) {
        controllers[controller.id] = controller;
    }

    public PlatformController? get_controller (string id) {
        return controllers[id];
    }

    public PlatformController[] get_controllers () {
        PlatformController[] ret = {};
        var list = new List<PlatformController> ();

        foreach (var id in controllers.get_keys ()) {
            if (id == default_controller)
                ret += get_controller (id);
            else
                list.prepend (get_controller (id));
        }

        list.sort (PlatformController.compare);

        foreach (var controller in list)
            ret += controller;

        return ret;
    }
}
