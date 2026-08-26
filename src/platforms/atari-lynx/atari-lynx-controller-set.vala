// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.AtariLynx.Controller : Highscore.Controller {
    public Controller (Hs.Platform platform, Game? game, string id) {
        Object (platform: platform, game: game, id: id);
    }

    construct {
        name = _("Atari Lynx");

        add_sections ("joypad", "face-buttons", "menu", null);

        var control = new DpadControl ("joypad", _("Joypad"));
        control.activate.connect (dpad_pressed_cb);
        add_control ("joypad", control);

        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "a", _("A Button"), Hs.AtariLynxButton.A,
            "b", _("B Button"), Hs.AtariLynxButton.B,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "option1", _("Option 1"), Hs.AtariLynxButton.OPTION1,
            "option2", _("Option 2"), Hs.AtariLynxButton.OPTION2,
            "pause",   _("Pause"),    Hs.AtariLynxButton.PAUSE,
            null
        );
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->atari_lynx.buttons, button, pressed);
        });
    }

    private static void dpad_pressed_cb (
        Runner runner,
        uint player,
        InputDirection direction,
        bool pressed
    ) {
        // Games running in portrait orientations will use the dpad accordingly
        // We always display it upright, so rotate what inputs we report instead
        var metadata = runner.game.metadata as Metadata;
        switch (metadata.rotation) {
            case NONE:
                break;
            case LEFT:
                direction = direction.rotate_clockwise ();
                break;
            case RIGHT:
                direction = direction.rotate_counterclockwise ();
                break;
            default:
                assert_not_reached ();
        }

        Hs.AtariLynxButton button;
        switch (direction) {
            case UP:
                button = UP;
                break;
            case DOWN:
                button = DOWN;
                break;
            case LEFT:
                button = LEFT;
                break;
            case RIGHT:
                button = RIGHT;
                break;
            default:
                assert_not_reached ();
        }

        set_pressed (runner, player, button, pressed);
    }
}

public class Highscore.AtariLynx.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = ATARI_LYNX;

        add_controller_id ("atari-lynx");
    }

    protected override Highscore.Controller? create_controller (string id) {
        if (id == "atari-lynx")
            return new Controller (platform, game, id);

        return null;
    }
}
