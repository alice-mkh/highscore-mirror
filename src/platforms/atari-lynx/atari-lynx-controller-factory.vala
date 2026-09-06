// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.AtariLynx.Controller : Highscore.Controller {
    private DpadControl joypad;
    private ButtonControl a;
    private ButtonControl b;
    private ButtonControl option1;
    private ButtonControl option2;
    private ButtonControl pause;

    public Controller (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        name = _("Atari Lynx");

        joypad = new DpadControl ("joypad", _("Joypad"));
        add_control ("joypad", joypad);

        a = new ButtonControl ("a", _("A Button"));
        b = new ButtonControl ("b", _("B Button"));
        add_controls ("face-buttons", a, b, null);

        option1 = new ButtonControl ("option1", _("Option 1"));
        option2 = new ButtonControl ("option2", _("Option 2"));
        pause   = new ButtonControl ("pause",   _("Pause"));
        add_controls ("menu", option1, option2, pause, null);
    }

    private bool is_joypad_pressed (InputDirection dir) {
        // Games running in portrait orientations will use the dpad accordingly
        // We always display it upright, so rotate what inputs we report instead
        var metadata = runner.game.metadata as Metadata;
        switch (metadata.rotation) {
            case NONE:
                break;
            case LEFT:
                dir = dir.rotate_counterclockwise ();
                break;
            case RIGHT:
                dir = dir.rotate_clockwise ();
                break;
            default:
                assert_not_reached ();
        }

        return joypad.get_pressed (dir);
    }

    protected override void write_state (Hs.InputState* state) {
        uint32 buttons = 0;

        set_bit (ref buttons, Hs.AtariLynxButton.UP,      is_joypad_pressed (UP));
        set_bit (ref buttons, Hs.AtariLynxButton.DOWN,    is_joypad_pressed (DOWN));
        set_bit (ref buttons, Hs.AtariLynxButton.LEFT,    is_joypad_pressed (LEFT));
        set_bit (ref buttons, Hs.AtariLynxButton.RIGHT,   is_joypad_pressed (RIGHT));
        set_bit (ref buttons, Hs.AtariLynxButton.A,       a.get_pressed ());
        set_bit (ref buttons, Hs.AtariLynxButton.B,       b.get_pressed ());
        set_bit (ref buttons, Hs.AtariLynxButton.OPTION1, option1.get_pressed ());
        set_bit (ref buttons, Hs.AtariLynxButton.OPTION2, option2.get_pressed ());
        set_bit (ref buttons, Hs.AtariLynxButton.PAUSE,   pause.get_pressed ());

        state->atari_lynx.buttons = buttons;
    }
}

internal class Highscore.AtariLynx.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = ATARI_LYNX;

        add_controller_id ("atari-lynx");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "atari-lynx")
            return new Controller (platform, game, runner, player, id);

        return null;
    }
}
