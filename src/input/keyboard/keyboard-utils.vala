// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.KeyboardUtils {
    private string get_modifier_label (Keyboard.Key key) {
        string label, subscript;

        switch (key) {
            case LEFT_SHIFT:
            case RIGHT_SHIFT:
                label = C_("keyboard label", "Shift");
                break;
            case LEFT_CTRL:
            case RIGHT_CTRL:
                label = C_("keyboard label", "Ctrl");
                break;
            case LEFT_ALT:
            case RIGHT_ALT:
                label = C_("keyboard label", "Alt");
                break;
            case LEFT_SUPER:
            case RIGHT_SUPER:
                label = C_("keyboard label", "Super");
                break;
            default:
                assert_not_reached ();
        }

        switch (key) {
            case LEFT_SHIFT:
            case LEFT_CTRL:
            case LEFT_ALT:
            case LEFT_SUPER:
                subscript = C_("keyboard side marker", "L");
                break;
            case RIGHT_SHIFT:
            case RIGHT_CTRL:
            case RIGHT_ALT:
            case RIGHT_SUPER:
                subscript = C_("keyboard side marker", "R");
                break;
            default:
                assert_not_reached ();
        }

        return "%s <small><b>%s</b></small>".printf (label, subscript);
    }

    internal string get_key_label (Keyboard.Key key) {
        switch (key) {
            case NONE:
                return "";
            case LEFT_SHIFT:
            case RIGHT_SHIFT:
            case LEFT_CTRL:
            case RIGHT_CTRL:
            case LEFT_ALT:
            case RIGHT_ALT:
            case LEFT_SUPER:
            case RIGHT_SUPER:
                return get_modifier_label (key);
            case UP:
                return "↑";
            case DOWN:
                return "↓";
            case LEFT:
                return "←";
            case RIGHT:
                return "→";
            case SPACE:
                return "␣";
            case ENTER:
                return "⏎";
            case PAGE_UP:
                return C_("keyboard label", "Page Up");
            case PAGE_DOWN:
                return C_("keyboard label", "Page Down");
            default:
                uint keyval = key.get_keyval ();
                var label = Gtk.accelerator_get_label (keyval, 0);
                return Markup.escape_text (label);
        }
    }
}
