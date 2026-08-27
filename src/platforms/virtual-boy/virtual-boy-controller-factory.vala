// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.VirtualBoy.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Virtual Boy");

        add_sections (
            "ldpad", "rdpad", "face-buttons", "shoulder-buttons", "menu", null
        );

        ControlHelpers.add_dpad (
            this, set_pressed,
            "ldpad", _("Left Control Pad"),
            Hs.VirtualBoyButton.L_UP,
            Hs.VirtualBoyButton.L_DOWN,
            Hs.VirtualBoyButton.L_LEFT,
            Hs.VirtualBoyButton.L_RIGHT
        );
        ControlHelpers.add_dpad (
            this, set_pressed,
            "rdpad", _("Right Control Pad"),
            Hs.VirtualBoyButton.R_UP,
            Hs.VirtualBoyButton.R_DOWN,
            Hs.VirtualBoyButton.R_LEFT,
            Hs.VirtualBoyButton.R_RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.VirtualBoyButton.A,
            "b", _("B Button"), Hs.VirtualBoyButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "shoulder-buttons",
            "l", _("L Button"), Hs.VirtualBoyButton.L,
            "r", _("R Button"), Hs.VirtualBoyButton.R,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select"), Hs.VirtualBoyButton.SELECT,
            "start",  _("Start"),  Hs.VirtualBoyButton.START,
            null
        );

        get_control ("a").color = RED;
        get_control ("b").color = RED;
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->virtual_boy.buttons, button, pressed);
        });
    }
}

public class Highscore.VirtualBoy.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = VIRTUAL_BOY;

        add_controller_id ("virtual-boy");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "virtual-boy")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
