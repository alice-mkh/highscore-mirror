// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.PlatformControllerSet : Object {
    public Hs.Platform platform { get; protected set; }
    public Game? game { get; construct; }
    public uint n_players { get; protected set; default = 1; }

    public string default_controller { get; protected set; }

    private GenericSet<string> controller_ids;

    construct {
        controller_ids = new GenericSet<string> (str_hash, str_equal);
    }

    protected void add_controller_id (string id) {
        controller_ids.add (id);

        if (default_controller == null)
            default_controller = id;
    }

    public abstract PlatformController? create_controller (string id);

    public PlatformController[] get_controllers () {
        PlatformController[] ret = {};
        var list = new List<PlatformController> ();

        foreach (var id in controller_ids.get_values ()) {
            if (id == default_controller)
                ret += create_controller (id);
            else
                list.prepend (create_controller (id));
        }

        list.sort (PlatformController.compare);

        foreach (var controller in list)
            ret += controller;

        return ret;
    }
}

