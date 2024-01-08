// This file is part of Highscore. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/World/Highscore2/platforms/atari-2600/atari-2600-switch-menu.ui")]
public class Highscore.Atari2600SwitchMenu : Adw.Bin {
    [GtkChild]
    private unowned SwitchIcon icon;

    public Hs.Atari2600TVType tv_type { get; set; }
    public Hs.Atari2600Difficulty left_difficulty { get; set; }
    public Hs.Atari2600Difficulty right_difficulty { get; set; }

    public signal void game_select ();
    public signal void game_reset ();

    construct {
        notify["tv-type"].connect (() => {
            icon.set_switch_state (0, (bool) tv_type);
        });
        notify["left-difficulty"].connect (() => {
            icon.set_switch_state (1, (bool) left_difficulty);
        });
        notify["right-difficulty"].connect (() => {
            icon.set_switch_state (2, (bool) right_difficulty);
        });
    }

    static construct {
        install_property_action ("atari2600.tv-type", "tv-type");
        install_property_action ("atari2600.left-difficulty", "left-difficulty");
        install_property_action ("atari2600.right-difficulty", "right-difficulty");
        install_action ("atari2600.game-select", null, widget => {
            var self = widget as Atari2600SwitchMenu;
            self.game_select ();
        });
        install_action ("atari2600.game-reset", null, widget => {
            var self = widget as Atari2600SwitchMenu;
            self.game_reset ();
        });
    }
}
