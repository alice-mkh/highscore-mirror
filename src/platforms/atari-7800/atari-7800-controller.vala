// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Atari7800.Controller {
    internal Hs.Atari7800Controller? from_string (string str) {
        if (str == "none")
            return NONE;

        if (str == "joystick")
            return JOYSTICK;

        if (str == "lightgun")
            return LIGHTGUN;

        return null;
    }

    internal string to_string (Hs.Atari7800Controller controller) {
        switch (controller) {
            case NONE:
                return "none";
            case JOYSTICK:
                return "joystick";
            case LIGHTGUN:
                return "lightgun";
            default:
                assert_not_reached ();
        }
    }
}
