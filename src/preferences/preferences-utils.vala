// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.PreferencesUtils {
    public void push_page (Gtk.Widget widget, Adw.NavigationPage page) {
        var dialog = widget.get_ancestor (typeof (PreferencesDialog)) as PreferencesDialog;

        assert (dialog != null);

        dialog.push_page (page);
    }
}
