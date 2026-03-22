// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game, Region region) {
        Object (game: game, region: region);
    }

    construct {
        platform = WONDERSWAN;

        var controller = new PlatformController (
            game, "wonderswan-landscape", _("WonderSwan (Landscape)")
        );
        controller.add_sections ("x", "y", "ab", "menu", "shortcuts", null);

        controller.get_section ("x").title = _("X Buttons");
        controller.get_section ("y").title = _("Y Buttons");

        ControlHelpers.add_buttons_full (
            controller, set_pressed, "x",
            "x1", _("X1 Button"), _("X1"), Hs.WonderSwanButton.X1,
            "x2", _("X2 Button"), _("X2"), Hs.WonderSwanButton.X2,
            "x3", _("X3 Button"), _("X3"), Hs.WonderSwanButton.X3,
            "x4", _("X4 Button"), _("X4"), Hs.WonderSwanButton.X4,
            null
        );
        ControlHelpers.add_buttons_full (
            controller, set_pressed, "y",
            "y1", _("Y1 Button"), _("Y1"), Hs.WonderSwanButton.Y1,
            "y2", _("Y2 Button"), _("Y2"), Hs.WonderSwanButton.Y2,
            "y3", _("Y3 Button"), _("Y3"), Hs.WonderSwanButton.Y3,
            "y4", _("Y4 Button"), _("Y4"), Hs.WonderSwanButton.Y4,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "ab",
            "a", _("A Button"), Hs.WonderSwanButton.A,
            "b", _("B Button"), Hs.WonderSwanButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "start", _("Start Button"), Hs.WonderSwanButton.START,
            null
        );

        var shortcut = new ButtonControl ("rotate", _("Rotate to Portrait"));
        shortcut.activate.connect (rotate_cb);
        controller.add_control ("shortcuts", shortcut);

        add_controller (controller);

        // portrait

        controller = new PlatformController (
            game,
            "wonderswan-portrait",
            _("WonderSwan (Portrait)"),
            "platform-wonderswan-portrait-symbolic"
        );
        controller.add_sections ("x", "y", "ab", "menu", "shortcuts", null);

        controller.get_section ("x").title = _("X Buttons");
        controller.get_section ("y").title = _("Y Buttons");

        ControlHelpers.add_buttons (
            controller, set_pressed, "x",
            "x1", _("X1"), Hs.WonderSwanButton.X1,
            "x2", _("X2"), Hs.WonderSwanButton.X2,
            "x3", _("X3"), Hs.WonderSwanButton.X3,
            "x4", _("X4"), Hs.WonderSwanButton.X4,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "y",
            "y1", _("Y1"), Hs.WonderSwanButton.Y1,
            "y2", _("Y2"), Hs.WonderSwanButton.Y2,
            "y3", _("Y3"), Hs.WonderSwanButton.Y3,
            "y4", _("Y4"), Hs.WonderSwanButton.Y4,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "ab",
            "a", _("A Button"), Hs.WonderSwanButton.A,
            "b", _("B Button"), Hs.WonderSwanButton.B,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "start", _("Start Button"), Hs.WonderSwanButton.START,
            null
        );

        shortcut = new ButtonControl ("rotate", _("Rotate to Landscape"));
        shortcut.activate.connect (rotate_cb);
        controller.add_control ("shortcuts", shortcut);

        add_controller (controller);

        default_controller = "wonderswan-landscape";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->wonderswan.buttons, button, pressed);
        });
    }

    private static void rotate_cb (Runner runner, uint player, bool pressed) {
        if (runner.paused || !pressed)
            return;

        var delegate = runner.delegate as RunnerDelegate;
        delegate.rotate ();
    }
}
