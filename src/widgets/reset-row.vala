// This file is part of Highscore. License: GPL-3.0-or-later

internal interface Highscore.ResetRow : Adw.PreferencesRow {
    public signal void reset ();

    public abstract bool modified { get; set; }
}
