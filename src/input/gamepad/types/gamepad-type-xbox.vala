// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadTypeXbox : GamepadType {
    public enum Model {
        XBOX_360,
        XBOX_ONE,
        XBOX_SERIES_SX,
    }

    public Model model { get; construct; }

    public GamepadTypeXbox (Model model) {
        Object (model: model);
    }

    construct {
        category_id = "xbox";
        category_name = _("Xbox");

        switch (model) {
            case XBOX_360:
                id = "xbox-360";
                name = _("Xbox 360");
                break;
            case XBOX_ONE:
                id = "xbox-one";
                name = _("Xbox One");
                break;
            case XBOX_SERIES_SX:
                id = "xbox-series-sx";
                name = _("Xbox Series S|X");
                break;
            default:
                assert_not_reached ();
        }

        set_dpad (_("Directional Pad"));

        add_button (SOUTH, _("A"), "a");
        add_button (EAST,  _("B"), "b");
        add_button (WEST,  _("X"), "x");
        add_button (NORTH, _("Y"), "y");

        if (model == XBOX_360) {
            add_button (SELECT, _("Back"),  "xbox-back");
            add_button (START,  _("Start"), "xbox-start");
        } else {
            add_button (SELECT, _("View"), "xbox-view");
            add_button (START,  _("Menu"), "xbox-menu");
        }

        add_button (L, _("LB"), "lb");
        add_button (R, _("RB"), "rb");

        add_trigger (LEFT,  _("LT"), "lt");
        add_trigger (RIGHT, _("RT"), "rt");

        if (model == XBOX_360) {
            add_button (L3, _("L"));
            add_button (R3, _("R"));
        } else {
            add_button (L3, _("LS"));
            add_button (R3, _("RS"));
        }

        add_button (
            HOME, (model == XBOX_360) ? _("Xbox Guide") : _("Xbox"), "home"
        );

        if (model == XBOX_SERIES_SX) {
            add_button (MISC1, _("Share"), "xbox-share");
            misc2_position = BOTTOM_CENTER;
        }

        add_stick (LEFT,  _("Left Stick"));
        add_stick (RIGHT, _("Right Stick"));

        left_stick_above_dpad = true;
    }

    public static GamepadType[] get_types () {
        return {
            new GamepadTypeXbox (XBOX_360),
            new GamepadTypeXbox (XBOX_ONE),
            new GamepadTypeXbox (XBOX_SERIES_SX),
        };
    }
}
