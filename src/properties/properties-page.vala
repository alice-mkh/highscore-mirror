// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.PropertiesPage : Adw.NavigationPage {
    public Game game { get; construct; }

    private inline PropertiesDialog get_dialog () {
        var dialog = get_ancestor (typeof (PropertiesDialog)) as PropertiesDialog;

        assert (dialog != null);

        return dialog;
    }

    protected void add_toast (Adw.Toast toast) {
        get_dialog ().add_toast (toast);
    }

    protected void push_page (Adw.NavigationPage page) {
        get_dialog ().push_page (page);
    }

    protected void pop () {
        get_dialog ().pop_page ();
    }
}
