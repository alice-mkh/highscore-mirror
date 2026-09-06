// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.PlatformProperties : Adw.Bin {
    public Game game { get; construct; }

    private inline PropertiesDialog get_dialog () {
        return get_ancestor (typeof (PropertiesDialog)) as PropertiesDialog;
    }

    protected void resize_dialog () {
        var dialog = get_dialog ();

        if (likely (dialog != null))
            dialog.resize ();
    }
}
