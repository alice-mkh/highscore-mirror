// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.KeyError {
    INVALID_KEY,
    UNKNOWN_KEY,
}

namespace Highscore.KeyboardUtils {
    public uint get_layout_independent_keyval (uint keycode) {
        try {
            return LinuxKeycodes.get_keyval (keycode - 8);
        } catch (Error e) {
            return 0;
        }
    }

    private string get_modifier_label (uint keyval) {
        string label, subscript;

        switch (keyval) {
            case Gdk.Key.Shift_L:
            case Gdk.Key.Shift_R:
                label = C_("keyboard label", "Shift");
                break;
            case Gdk.Key.Control_L:
            case Gdk.Key.Control_R:
                label = C_("keyboard label", "Ctrl");
                break;
            case Gdk.Key.Alt_L:
            case Gdk.Key.Alt_R:
                label = C_("keyboard label", "Alt");
                break;
            case Gdk.Key.Meta_L:
            case Gdk.Key.Meta_R:
                label = C_("keyboard label", "Meta");
                break;
            case Gdk.Key.Super_L:
            case Gdk.Key.Super_R:
                label = C_("keyboard label", "Super");
                break;
            case Gdk.Key.Hyper_L:
            case Gdk.Key.Hyper_R:
                label = C_("keyboard label", "Hyper");
                break;
            default:
                assert_not_reached ();
        }

        switch (keyval) {
            case Gdk.Key.Shift_L:
            case Gdk.Key.Control_L:
            case Gdk.Key.Alt_L:
            case Gdk.Key.Meta_L:
            case Gdk.Key.Super_L:
            case Gdk.Key.Hyper_L:
                subscript = C_("keyboard side marker", "L");
                break;
            case Gdk.Key.Shift_R:
            case Gdk.Key.Control_R:
            case Gdk.Key.Alt_R:
            case Gdk.Key.Meta_R:
            case Gdk.Key.Super_R:
            case Gdk.Key.Hyper_R:
                subscript = C_("keyboard side marker", "R");
                break;
            default:
                assert_not_reached ();
        }

        return "%s <small><b>%s</b></small>".printf (label, subscript);
    }

    public string get_key_label (uint keyval) {
        switch (keyval) {
            case Gdk.Key.Shift_L:
            case Gdk.Key.Shift_R:
            case Gdk.Key.Control_L:
            case Gdk.Key.Control_R:
            case Gdk.Key.Alt_L:
            case Gdk.Key.Alt_R:
            case Gdk.Key.Meta_L:
            case Gdk.Key.Meta_R:
            case Gdk.Key.Super_L:
            case Gdk.Key.Super_R:
            case Gdk.Key.Hyper_L:
            case Gdk.Key.Hyper_R:
                return get_modifier_label (keyval);
            case Gdk.Key.Up:
                return "↑";
            case Gdk.Key.Down:
                return "↓";
            case Gdk.Key.Left:
                return "←";
            case Gdk.Key.Right:
                return "→";
            case Gdk.Key.space:
                return "␣";
            case Gdk.Key.Return:
                return "⏎";
            case Gdk.Key.Page_Up:
                return C_("keyboard label", "Page Up");
            case Gdk.Key.Page_Down:
                return C_("keyboard label", "Page Down");
            default:
                break;
        }

        var label = Gtk.accelerator_get_label (keyval, 0);

        return Markup.escape_text (label);
    }

    public uint parse_keyval (string name) throws KeyError {
        var keyval = Gdk.keyval_from_name (name);
        if (keyval == Gdk.Key.VoidSymbol)
            throw new KeyError.INVALID_KEY ("Invalid key: “%s”", name);

        return Gdk.keyval_to_lower (keyval);
    }
}
