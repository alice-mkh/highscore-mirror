// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.PreferencesPage : Adw.PreferencesPage {
    protected void show_toast (Adw.Toast toast) {
        var dialog = get_ancestor (typeof (Adw.PreferencesDialog) )as Adw.PreferencesDialog;

        assert (dialog != null);

        dialog.add_toast (toast);
    }

    protected void push_subpage (Adw.NavigationPage page) {
        var dialog = get_ancestor (typeof (Adw.PreferencesDialog) )as Adw.PreferencesDialog;

        assert (dialog != null);

        dialog.push_subpage (page);
    }
}
