// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.LinuxKeycodes {
    private HashTable<uint, uint>? linux_to_gdk;
    private HashTable<uint, uint>? gdk_to_linux;

    public uint get_keyval (uint keycode) throws KeyError {
        ensure ();

        if (!(keycode in linux_to_gdk))
            throw new KeyError.UNKNOWN_KEY ("Unknown keycode: %u", keycode);

        return linux_to_gdk[keycode];
    }

    public uint get_keycode (uint keyval) throws KeyError {
        ensure ();

        if (!(keyval in gdk_to_linux)) {
            throw new KeyError.UNKNOWN_KEY (
                "Unknown keyval: %s (%u)",
                Gtk.accelerator_name (keyval, 0),
                keyval
            );
        }

        return gdk_to_linux[keyval];
    }

    private inline void map_key (int keycode, uint keyval) {
        if (!(keycode in linux_to_gdk))
            linux_to_gdk[keycode] = keyval;

        if (!(keyval in gdk_to_linux))
            gdk_to_linux[keyval] = keycode;
    }

    private void ensure () {
        if (linux_to_gdk != null)
            return;

        linux_to_gdk = new HashTable<uint, uint> (direct_hash, direct_equal);
        gdk_to_linux = new HashTable<uint, uint> (direct_hash, direct_equal);

        map_key (Linux.Input.KEY_ESC, Gdk.Key.Escape);

        map_key (Linux.Input.KEY_F1,  Gdk.Key.F1);
        map_key (Linux.Input.KEY_F2,  Gdk.Key.F2);
        map_key (Linux.Input.KEY_F3,  Gdk.Key.F3);
        map_key (Linux.Input.KEY_F4,  Gdk.Key.F4);
        map_key (Linux.Input.KEY_F5,  Gdk.Key.F5);
        map_key (Linux.Input.KEY_F6,  Gdk.Key.F6);
        map_key (Linux.Input.KEY_F7,  Gdk.Key.F7);
        map_key (Linux.Input.KEY_F8,  Gdk.Key.F8);
        map_key (Linux.Input.KEY_F9,  Gdk.Key.F9);
        map_key (Linux.Input.KEY_F10, Gdk.Key.F10);
        map_key (Linux.Input.KEY_F11, Gdk.Key.F11);
        map_key (Linux.Input.KEY_F12, Gdk.Key.F12);
        map_key (Linux.Input.KEY_F13, Gdk.Key.F13);
        map_key (Linux.Input.KEY_F14, Gdk.Key.F14);
        map_key (Linux.Input.KEY_F15, Gdk.Key.F15);
        map_key (Linux.Input.KEY_F16, Gdk.Key.F16);
        map_key (Linux.Input.KEY_F17, Gdk.Key.F17);
        map_key (Linux.Input.KEY_F18, Gdk.Key.F18);
        map_key (Linux.Input.KEY_F19, Gdk.Key.F19);
        map_key (Linux.Input.KEY_F20, Gdk.Key.F20);
        map_key (Linux.Input.KEY_F21, Gdk.Key.F21);
        map_key (Linux.Input.KEY_F22, Gdk.Key.F22);
        map_key (Linux.Input.KEY_F23, Gdk.Key.F23);
        map_key (Linux.Input.KEY_F24, Gdk.Key.F24);

        map_key (Linux.Input.KEY_GRAVE,     Gdk.Key.grave);
        map_key (Linux.Input.KEY_0,         Gdk.Key.@0);
        map_key (Linux.Input.KEY_1,         Gdk.Key.@1);
        map_key (Linux.Input.KEY_2,         Gdk.Key.@2);
        map_key (Linux.Input.KEY_3,         Gdk.Key.@3);
        map_key (Linux.Input.KEY_4,         Gdk.Key.@4);
        map_key (Linux.Input.KEY_5,         Gdk.Key.@5);
        map_key (Linux.Input.KEY_6,         Gdk.Key.@6);
        map_key (Linux.Input.KEY_7,         Gdk.Key.@7);
        map_key (Linux.Input.KEY_8,         Gdk.Key.@8);
        map_key (Linux.Input.KEY_9,         Gdk.Key.@9);
        map_key (Linux.Input.KEY_MINUS,     Gdk.Key.minus);
        map_key (Linux.Input.KEY_EQUAL,     Gdk.Key.equal);
        map_key (Linux.Input.KEY_BACKSPACE, Gdk.Key.BackSpace);

        map_key (Linux.Input.KEY_TAB,        Gdk.Key.Tab);
        map_key (Linux.Input.KEY_Q,          Gdk.Key.q);
        map_key (Linux.Input.KEY_Q,          Gdk.Key.Q);
        map_key (Linux.Input.KEY_W,          Gdk.Key.w);
        map_key (Linux.Input.KEY_W,          Gdk.Key.W);
        map_key (Linux.Input.KEY_E,          Gdk.Key.e);
        map_key (Linux.Input.KEY_E,          Gdk.Key.E);
        map_key (Linux.Input.KEY_R,          Gdk.Key.r);
        map_key (Linux.Input.KEY_R,          Gdk.Key.R);
        map_key (Linux.Input.KEY_T,          Gdk.Key.t);
        map_key (Linux.Input.KEY_T,          Gdk.Key.T);
        map_key (Linux.Input.KEY_Y,          Gdk.Key.y);
        map_key (Linux.Input.KEY_Y,          Gdk.Key.Y);
        map_key (Linux.Input.KEY_U,          Gdk.Key.u);
        map_key (Linux.Input.KEY_U,          Gdk.Key.U);
        map_key (Linux.Input.KEY_I,          Gdk.Key.i);
        map_key (Linux.Input.KEY_I,          Gdk.Key.I);
        map_key (Linux.Input.KEY_O,          Gdk.Key.o);
        map_key (Linux.Input.KEY_O,          Gdk.Key.O);
        map_key (Linux.Input.KEY_P,          Gdk.Key.p);
        map_key (Linux.Input.KEY_P,          Gdk.Key.P);
        map_key (Linux.Input.KEY_LEFTBRACE,  Gdk.Key.bracketleft);
        map_key (Linux.Input.KEY_RIGHTBRACE, Gdk.Key.bracketright);
        map_key (Linux.Input.KEY_ENTER,      Gdk.Key.Return);

        map_key (Linux.Input.KEY_CAPSLOCK,   Gdk.Key.Caps_Lock);
        map_key (Linux.Input.KEY_A,          Gdk.Key.a);
        map_key (Linux.Input.KEY_A,          Gdk.Key.A);
        map_key (Linux.Input.KEY_S,          Gdk.Key.s);
        map_key (Linux.Input.KEY_S,          Gdk.Key.S);
        map_key (Linux.Input.KEY_D,          Gdk.Key.d);
        map_key (Linux.Input.KEY_D,          Gdk.Key.D);
        map_key (Linux.Input.KEY_F,          Gdk.Key.f);
        map_key (Linux.Input.KEY_F,          Gdk.Key.F);
        map_key (Linux.Input.KEY_G,          Gdk.Key.g);
        map_key (Linux.Input.KEY_G,          Gdk.Key.G);
        map_key (Linux.Input.KEY_H,          Gdk.Key.h);
        map_key (Linux.Input.KEY_H,          Gdk.Key.H);
        map_key (Linux.Input.KEY_J,          Gdk.Key.j);
        map_key (Linux.Input.KEY_J,          Gdk.Key.J);
        map_key (Linux.Input.KEY_K,          Gdk.Key.k);
        map_key (Linux.Input.KEY_K,          Gdk.Key.K);
        map_key (Linux.Input.KEY_L,          Gdk.Key.l);
        map_key (Linux.Input.KEY_L,          Gdk.Key.L);
        map_key (Linux.Input.KEY_SEMICOLON,  Gdk.Key.semicolon);
        map_key (Linux.Input.KEY_APOSTROPHE, Gdk.Key.apostrophe);
        map_key (Linux.Input.KEY_BACKSLASH,  Gdk.Key.backslash);

        map_key (Linux.Input.KEY_LEFTSHIFT,  Gdk.Key.Shift_L);
        map_key (Linux.Input.KEY_Z,          Gdk.Key.z);
        map_key (Linux.Input.KEY_Z,          Gdk.Key.Z);
        map_key (Linux.Input.KEY_X,          Gdk.Key.x);
        map_key (Linux.Input.KEY_X,          Gdk.Key.X);
        map_key (Linux.Input.KEY_C,          Gdk.Key.c);
        map_key (Linux.Input.KEY_C,          Gdk.Key.C);
        map_key (Linux.Input.KEY_V,          Gdk.Key.v);
        map_key (Linux.Input.KEY_V,          Gdk.Key.V);
        map_key (Linux.Input.KEY_B,          Gdk.Key.b);
        map_key (Linux.Input.KEY_B,          Gdk.Key.B);
        map_key (Linux.Input.KEY_N,          Gdk.Key.n);
        map_key (Linux.Input.KEY_N,          Gdk.Key.N);
        map_key (Linux.Input.KEY_M,          Gdk.Key.m);
        map_key (Linux.Input.KEY_M,          Gdk.Key.M);
        map_key (Linux.Input.KEY_COMMA,      Gdk.Key.comma);
        map_key (Linux.Input.KEY_DOT,        Gdk.Key.period);
        map_key (Linux.Input.KEY_SLASH,      Gdk.Key.slash);
        map_key (Linux.Input.KEY_RIGHTSHIFT, Gdk.Key.Shift_R);

        map_key (Linux.Input.KEY_LEFTCTRL,   Gdk.Key.Control_L);
        map_key (Linux.Input.KEY_LEFTMETA,   Gdk.Key.Super_L);
        map_key (Linux.Input.KEY_LEFTALT,    Gdk.Key.Alt_L);
        map_key (Linux.Input.KEY_SPACE,      Gdk.Key.space);
        map_key (Linux.Input.KEY_RIGHTALT,   Gdk.Key.Alt_R);
        map_key (Linux.Input.KEY_RIGHTALT,   Gdk.Key.ISO_Level3_Shift); // AltGr
        map_key (Linux.Input.KEY_RIGHTMETA,  Gdk.Key.Super_R);
        map_key (Linux.Input.KEY_RIGHTCTRL,  Gdk.Key.Control_R);
        map_key (Linux.Input.KEY_COMPOSE,    Gdk.Key.Menu); // Huh?

        map_key (Linux.Input.KEY_ZENKAKUHANKAKU,   Gdk.Key.Zenkaku_Hankaku);
        map_key (Linux.Input.KEY_RO,               Gdk.Key.Romaji);
        map_key (Linux.Input.KEY_KATAKANA,         Gdk.Key.Katakana);
        map_key (Linux.Input.KEY_HIRAGANA,         Gdk.Key.Hiragana);
        map_key (Linux.Input.KEY_HENKAN,           Gdk.Key.Henkan);
        map_key (Linux.Input.KEY_KATAKANAHIRAGANA, Gdk.Key.Hiragana_Katakana);
        map_key (Linux.Input.KEY_MUHENKAN,         Gdk.Key.Muhenkan);

        map_key (Linux.Input.KEY_HANGUEL, Gdk.Key.Hangul);
        map_key (Linux.Input.KEY_HANJA,   Gdk.Key.Hangul_Hanja);
        map_key (Linux.Input.KEY_YEN,     Gdk.Key.yen);

        map_key (Linux.Input.KEY_SYSRQ,      Gdk.Key.Sys_Req);
        map_key (Linux.Input.KEY_LINEFEED,   Gdk.Key.Linefeed);
        map_key (Linux.Input.KEY_PRINT,      Gdk.Key.Print);
        map_key (Linux.Input.KEY_SCROLLLOCK, Gdk.Key.Scroll_Lock);
        map_key (Linux.Input.KEY_PAUSE,      Gdk.Key.Pause);
        map_key (Linux.Input.KEY_BREAK,      Gdk.Key.Break);

        map_key (Linux.Input.KEY_PAGEUP,   Gdk.Key.Page_Up);
        map_key (Linux.Input.KEY_PAGEDOWN, Gdk.Key.Page_Down);
        map_key (Linux.Input.KEY_HOME,     Gdk.Key.Home);
        map_key (Linux.Input.KEY_END,      Gdk.Key.End);
        map_key (Linux.Input.KEY_INSERT,   Gdk.Key.Insert);
        map_key (Linux.Input.KEY_DELETE,   Gdk.Key.Delete);

        map_key (Linux.Input.KEY_UP,    Gdk.Key.Up);
        map_key (Linux.Input.KEY_DOWN,  Gdk.Key.Down);
        map_key (Linux.Input.KEY_LEFT,  Gdk.Key.Left);
        map_key (Linux.Input.KEY_RIGHT, Gdk.Key.Right);

        map_key (Linux.Input.KEY_NUMLOCK,    Gdk.Key.Num_Lock);
        map_key (Linux.Input.KEY_KP0,        Gdk.Key.KP_0);
        map_key (Linux.Input.KEY_KP0,        Gdk.Key.KP_Insert);
        map_key (Linux.Input.KEY_KP1,        Gdk.Key.KP_1);
        map_key (Linux.Input.KEY_KP1,        Gdk.Key.KP_End);
        map_key (Linux.Input.KEY_KP2,        Gdk.Key.KP_2);
        map_key (Linux.Input.KEY_KP2,        Gdk.Key.KP_Down);
        map_key (Linux.Input.KEY_KP3,        Gdk.Key.KP_3);
        map_key (Linux.Input.KEY_KP3,        Gdk.Key.KP_Page_Down);
        map_key (Linux.Input.KEY_KP4,        Gdk.Key.KP_4);
        map_key (Linux.Input.KEY_KP4,        Gdk.Key.KP_Left);
        map_key (Linux.Input.KEY_KP5,        Gdk.Key.KP_5);
        map_key (Linux.Input.KEY_KP6,        Gdk.Key.KP_6);
        map_key (Linux.Input.KEY_KP6,        Gdk.Key.KP_Right);
        map_key (Linux.Input.KEY_KP7,        Gdk.Key.KP_7);
        map_key (Linux.Input.KEY_KP7,        Gdk.Key.KP_Home);
        map_key (Linux.Input.KEY_KP8,        Gdk.Key.KP_8);
        map_key (Linux.Input.KEY_KP8,        Gdk.Key.KP_Up);
        map_key (Linux.Input.KEY_KP9,        Gdk.Key.KP_9);
        map_key (Linux.Input.KEY_KP9,        Gdk.Key.KP_Page_Down);
        map_key (Linux.Input.KEY_KPDOT,      Gdk.Key.KP_Decimal);
        map_key (Linux.Input.KEY_KPDOT,      Gdk.Key.KP_Delete);
        map_key (Linux.Input.KEY_KPENTER,    Gdk.Key.KP_Enter);
        map_key (Linux.Input.KEY_KPPLUS,     Gdk.Key.KP_Add);
        map_key (Linux.Input.KEY_KPMINUS,    Gdk.Key.KP_Subtract);
        map_key (Linux.Input.KEY_KPASTERISK, Gdk.Key.KP_Multiply);
        map_key (Linux.Input.KEY_KPSLASH,    Gdk.Key.KP_Divide);
        map_key (Linux.Input.KEY_KPEQUAL,    Gdk.Key.KP_Equal);
    }
}
