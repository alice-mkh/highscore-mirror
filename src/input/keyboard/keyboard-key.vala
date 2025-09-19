// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Keyboard {
    public errordomain KeyError {
        INVALID_KEY,
        UNKNOWN_KEY,
    }

    public enum Key {
        ESCAPE,

        // F-keys
        F1,  F2,  F3,  F4,  F5,  F6,  F7,  F8,  F9,  F10, F11, F12,
        F13, F14, F15, F16, F17, F18, F19, F20, F21, F22, F23, F24,

        // Digit row
        GRAVE, @0, @1, @2, @3, @4, @5, @6, @7, @8, @9, MINUS, EQUAL, BACKSPACE,

        // Top row
        TAB, Q, W, E, R, T, Y, U, I, O, P, LEFT_BRACKET, RIGHT_BRACKET, ENTER,

        // Middle row
        CAPS_LOCK, A, S, D, F, G, H, J, K, L, SEMICOLON, APOSTROPHE, BACKSLASH,

        // Bottom row
        LEFT_SHIFT, ISO_BACKSLASH,
        Z, X, C, V, B, N, M, COMMA, PERIOD, SLASH, RIGHT_SHIFT,

        // Spacebar row
        LEFT_CTRL, LEFT_SUPER, LEFT_ALT,
        SPACE,
        RIGHT_ALT, RIGHT_SUPER, RIGHT_CTRL, MENU,

        // JIS (Japanese) keys
        ZENKAKU_HANKAKU, ROMAJI, KATAKANA, HIRAGANA, HIRAGANA_KATAKANA,
        HENKAN, MUHENKAN, YEN,

        // Korean keys
        HANGUL, HANJA,

        // System (top row)
        SYSRQ, LINEFEED, PRINT_SCREEN,
        SCROLL_LOCK, PAUSE, BREAK,

        // System (6-block)
        PAGE_UP, PAGE_DOWN, HOME, END, INSERT, DELETE,

        // Arrows
        UP, DOWN, LEFT, RIGHT,

        // Keypad
        NUM_LOCK,
        KP_0, KP_1, KP_2, KP_3, KP_4, KP_5, KP_6, KP_7, KP_8, KP_9,
        KP_DOT, KP_ENTER, KP_PLUS, KP_MINUS, KP_ASTERISK, KP_SLASH, KP_EQUAL;

        public uint get_keyval () {
            return BUTTON_KEYVALS[this];
        }

        public string get_name () {
            return Gtk.accelerator_name (get_keyval (), 0);
        }

        public static Key parse (string name) throws KeyError {
            var keyval = Gdk.keyval_from_name (name);
            if (keyval == Gdk.Key.VoidSymbol)
                throw new KeyError.INVALID_KEY ("Invalid key: “%s”", name);

            keyval = Gdk.keyval_to_lower (keyval);

            ensure_map ();

            if (keyval in keyval_to_key_map)
                return keyval_to_key_map[keyval];

            throw new KeyError.UNKNOWN_KEY ("Unknown key: “%s”", name);
        }

        public static Key? from_keycode (uint keycode) {
            try {
                return LinuxKeycodes.get_key (keycode);
            } catch (Error e) {
                return null;
            }
        }

        public static Key[] all () {
            Key[] ret = {};

            for (int i = 0; i < N_KEYS; i++)
                ret += (Key) i;

            return ret;
        }
    }

    public const int N_KEYS = Key.KP_EQUAL + 1;

    private const uint[] BUTTON_KEYVALS = {
        Gdk.Key.Escape,

        // F-keys
        Gdk.Key.F1,  Gdk.Key.F2,  Gdk.Key.F3,  Gdk.Key.F4,
        Gdk.Key.F5,  Gdk.Key.F6,  Gdk.Key.F7,  Gdk.Key.F8,
        Gdk.Key.F9,  Gdk.Key.F10, Gdk.Key.F11, Gdk.Key.F12,
        Gdk.Key.F13, Gdk.Key.F14, Gdk.Key.F15, Gdk.Key.F16,
        Gdk.Key.F17, Gdk.Key.F18, Gdk.Key.F19, Gdk.Key.F20,
        Gdk.Key.F21, Gdk.Key.F22, Gdk.Key.F23, Gdk.Key.F24,

        // Digit row
        Gdk.Key.grave,
        Gdk.Key.@0, Gdk.Key.@1, Gdk.Key.@2, Gdk.Key.@3, Gdk.Key.@4,
        Gdk.Key.@5, Gdk.Key.@6, Gdk.Key.@7, Gdk.Key.@8, Gdk.Key.@9,
        Gdk.Key.minus, Gdk.Key.equal, Gdk.Key.BackSpace,

        // Top row
        Gdk.Key.Tab,
        Gdk.Key.q, Gdk.Key.w, Gdk.Key.e, Gdk.Key.r, Gdk.Key.t,
        Gdk.Key.y, Gdk.Key.u, Gdk.Key.i, Gdk.Key.o, Gdk.Key.p,
        Gdk.Key.bracketleft, Gdk.Key.bracketright, Gdk.Key.Return,

        // Middle row
        Gdk.Key.Caps_Lock,
        Gdk.Key.a, Gdk.Key.s, Gdk.Key.d, Gdk.Key.f, Gdk.Key.g,
        Gdk.Key.h, Gdk.Key.j, Gdk.Key.k, Gdk.Key.l,
        Gdk.Key.semicolon, Gdk.Key.apostrophe, Gdk.Key.backslash,

        // Bottom row
        Gdk.Key.Shift_L,
        // Follow the UK ISO layout, but swap the positions of / and #
        // Their / is on the left and # is where / is for ANSI, but we'll
        // pretend they are the other way around so that ANSI / stays as is
        Gdk.Key.numbersign,
        Gdk.Key.z, Gdk.Key.x, Gdk.Key.c, Gdk.Key.v,
        Gdk.Key.b, Gdk.Key.n, Gdk.Key.m,
        Gdk.Key.comma, Gdk.Key.period, Gdk.Key.slash, Gdk.Key.Shift_R,

        // Spacebar row
        Gdk.Key.Control_L, Gdk.Key.Super_L, Gdk.Key.Alt_L,     Gdk.Key.space,
        Gdk.Key.Alt_R,     Gdk.Key.Super_R, Gdk.Key.Control_R, Gdk.Key.Menu,

        // JIS (Japanese) keys
        Gdk.Key.Zenkaku_Hankaku, Gdk.Key.Romaji, Gdk.Key.Katakana, Gdk.Key.Hiragana,
        Gdk.Key.Hiragana_Katakana, Gdk.Key.Henkan, Gdk.Key.Muhenkan, Gdk.Key.yen,

        // Korean keys
        Gdk.Key.Hangul, Gdk.Key.Hangul_Hanja,

        // System (top row)
        Gdk.Key.Sys_Req,     Gdk.Key.Linefeed, Gdk.Key.Print,
        Gdk.Key.Scroll_Lock, Gdk.Key.Pause,    Gdk.Key.Break,

        // System (6-block)
        Gdk.Key.Page_Up, Gdk.Key.Page_Down,
        Gdk.Key.Home,    Gdk.Key.End,
        Gdk.Key.Insert,  Gdk.Key.Delete,

        // Arrows
        Gdk.Key.Up, Gdk.Key.Down, Gdk.Key.Left, Gdk.Key.Right,

        // Keypad
        Gdk.Key.Num_Lock,    Gdk.Key.KP_0,
        Gdk.Key.KP_1,        Gdk.Key.KP_2,        Gdk.Key.KP_3,
        Gdk.Key.KP_4,        Gdk.Key.KP_5,        Gdk.Key.KP_6,
        Gdk.Key.KP_7,        Gdk.Key.KP_8,        Gdk.Key.KP_9,
        Gdk.Key.KP_Decimal,  Gdk.Key.KP_Enter,
        Gdk.Key.KP_Add,      Gdk.Key.KP_Subtract,
        Gdk.Key.KP_Multiply, Gdk.Key.KP_Divide,   Gdk.Key.KP_Equal,
    };

    private HashTable<uint, Key?>? keyval_to_key_map;

    private void ensure_map () {
        if (keyval_to_key_map != null)
            return;

        keyval_to_key_map = new HashTable<uint, Key?> (direct_hash, direct_equal);

        for (int i = 0; i < N_KEYS; i++)
            keyval_to_key_map[BUTTON_KEYVALS[i]] = (Key) i;
    }
}
