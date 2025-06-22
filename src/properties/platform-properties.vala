// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformProperties : Adw.Bin {
    public Game game { get; construct; }

    private inline PropertiesDialog get_dialog () {
        return get_ancestor (typeof (PropertiesDialog)) as PropertiesDialog;
    }

    protected void reset_height () {
        var dialog = get_dialog ();

        if (dialog != null)
            dialog.content_height = -1;
    }

    protected void show_toast (Adw.Toast toast) {
        var dialog = get_dialog ();

        assert (dialog != null);

        dialog.add_toast (toast);
    }

    protected void push_page (PropertiesPage page) {
        var dialog = get_dialog ();

        assert (dialog != null);

        dialog.push_page (page);
    }
}
