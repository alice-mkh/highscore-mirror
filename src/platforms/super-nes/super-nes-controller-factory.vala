// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.SuperNes.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();

        if (region == ASIA)
            name = _("Super Famicom Controller");
        else
            name = _("Super NES Controller");

        add_sections (
            "dpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Control Pad"),
            Hs.SuperNesButton.UP,
            Hs.SuperNesButton.DOWN,
            Hs.SuperNesButton.LEFT,
            Hs.SuperNesButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.SuperNesButton.A,
            "b", _("B Button"), Hs.SuperNesButton.B,
            "x", _("X Button"), Hs.SuperNesButton.X,
            "y", _("Y Button"), Hs.SuperNesButton.Y,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.SuperNesButton.L,
            "r", _("R Button"), Hs.SuperNesButton.R,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.SuperNesButton.SELECT,
            "start",  _("Start"),  Hs.SuperNesButton.START,
            null
        );

        if (region == NORTH_AMERICA) {
            get_control ("a").color = DARK_PURPLE;
            get_control ("b").color = DARK_PURPLE;
            get_control ("x").color = LIGHT_PURPLE;
            get_control ("y").color = LIGHT_PURPLE;
        } else {
            get_control ("a").color = RED;
            get_control ("b").color = YELLOW;
            get_control ("x").color = BLUE;
            get_control ("y").color = GREEN;
        }
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->super_nes.pad_buttons[player], button, pressed);
        });
    }
}

public class Highscore.SuperNes.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = SUPER_NES;
        n_players = Hs.SUPER_NES_MAX_PLAYERS;

        add_controller_id ("super-nes");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "super-nes")
            return new PadController (platform, game, runner, player, id);

        return null;
    }
}
