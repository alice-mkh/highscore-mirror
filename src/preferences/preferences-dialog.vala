// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-dialog.ui")]
public class Highscore.PreferencesDialog : Adw.PreferencesDialog {
    [GtkChild]
    private unowned PreferencesFirmwarePage firmware_page;

    public bool firmware_installed {
        get { return firmware_page.firmware_installed; }
    }
}
