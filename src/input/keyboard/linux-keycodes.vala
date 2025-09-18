// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.LinuxKeycodes {
    private HashTable<uint, uint>? keymap;

    public uint get_keyval (uint keycode) throws KeyError {
        ensure ();

        if (!(keycode in keymap))
            throw new KeyError.UNKNOWN_KEY ("Unknown keycode: %u", keycode);

        return keymap[keycode];
    }

    private void ensure () {
        if (keymap != null)
            return;

        keymap = new HashTable<uint, uint> (direct_hash, direct_equal);

        keymap[Linux.Input.KEY_ESC]              = Gdk.Key.Escape;

        keymap[Linux.Input.KEY_F1]               = Gdk.Key.F1;
        keymap[Linux.Input.KEY_F2]               = Gdk.Key.F2;
        keymap[Linux.Input.KEY_F3]               = Gdk.Key.F3;
        keymap[Linux.Input.KEY_F4]               = Gdk.Key.F4;
        keymap[Linux.Input.KEY_F5]               = Gdk.Key.F5;
        keymap[Linux.Input.KEY_F6]               = Gdk.Key.F6;
        keymap[Linux.Input.KEY_F7]               = Gdk.Key.F7;
        keymap[Linux.Input.KEY_F8]               = Gdk.Key.F8;
        keymap[Linux.Input.KEY_F9]               = Gdk.Key.F9;
        keymap[Linux.Input.KEY_F10]              = Gdk.Key.F10;
        keymap[Linux.Input.KEY_F11]              = Gdk.Key.F11;
        keymap[Linux.Input.KEY_F12]              = Gdk.Key.F12;
        keymap[Linux.Input.KEY_F13]              = Gdk.Key.F13;
        keymap[Linux.Input.KEY_F14]              = Gdk.Key.F14;
        keymap[Linux.Input.KEY_F15]              = Gdk.Key.F15;
        keymap[Linux.Input.KEY_F16]              = Gdk.Key.F16;
        keymap[Linux.Input.KEY_F17]              = Gdk.Key.F17;
        keymap[Linux.Input.KEY_F18]              = Gdk.Key.F18;
        keymap[Linux.Input.KEY_F19]              = Gdk.Key.F19;
        keymap[Linux.Input.KEY_F20]              = Gdk.Key.F20;
        keymap[Linux.Input.KEY_F21]              = Gdk.Key.F21;
        keymap[Linux.Input.KEY_F22]              = Gdk.Key.F22;
        keymap[Linux.Input.KEY_F23]              = Gdk.Key.F23;
        keymap[Linux.Input.KEY_F24]              = Gdk.Key.F24;

        keymap[Linux.Input.KEY_GRAVE]            = Gdk.Key.grave;
        keymap[Linux.Input.KEY_0]                = Gdk.Key.@0;
        keymap[Linux.Input.KEY_1]                = Gdk.Key.@1;
        keymap[Linux.Input.KEY_2]                = Gdk.Key.@2;
        keymap[Linux.Input.KEY_3]                = Gdk.Key.@3;
        keymap[Linux.Input.KEY_4]                = Gdk.Key.@4;
        keymap[Linux.Input.KEY_5]                = Gdk.Key.@5;
        keymap[Linux.Input.KEY_6]                = Gdk.Key.@6;
        keymap[Linux.Input.KEY_7]                = Gdk.Key.@7;
        keymap[Linux.Input.KEY_8]                = Gdk.Key.@8;
        keymap[Linux.Input.KEY_9]                = Gdk.Key.@9;
        keymap[Linux.Input.KEY_MINUS]            = Gdk.Key.minus;
        keymap[Linux.Input.KEY_EQUAL]            = Gdk.Key.equal;
        keymap[Linux.Input.KEY_BACKSPACE]        = Gdk.Key.BackSpace;

        keymap[Linux.Input.KEY_TAB]              = Gdk.Key.Tab;
        keymap[Linux.Input.KEY_Q]                = Gdk.Key.q;
        keymap[Linux.Input.KEY_W]                = Gdk.Key.w;
        keymap[Linux.Input.KEY_E]                = Gdk.Key.e;
        keymap[Linux.Input.KEY_R]                = Gdk.Key.r;
        keymap[Linux.Input.KEY_T]                = Gdk.Key.t;
        keymap[Linux.Input.KEY_Y]                = Gdk.Key.y;
        keymap[Linux.Input.KEY_U]                = Gdk.Key.u;
        keymap[Linux.Input.KEY_I]                = Gdk.Key.i;
        keymap[Linux.Input.KEY_O]                = Gdk.Key.o;
        keymap[Linux.Input.KEY_P]                = Gdk.Key.p;
        keymap[Linux.Input.KEY_LEFTBRACE]        = Gdk.Key.bracketleft;
        keymap[Linux.Input.KEY_RIGHTBRACE]       = Gdk.Key.bracketright;
        keymap[Linux.Input.KEY_ENTER]            = Gdk.Key.Return;

        keymap[Linux.Input.KEY_CAPSLOCK]         = Gdk.Key.Caps_Lock;
        keymap[Linux.Input.KEY_A]                = Gdk.Key.a;
        keymap[Linux.Input.KEY_S]                = Gdk.Key.s;
        keymap[Linux.Input.KEY_D]                = Gdk.Key.d;
        keymap[Linux.Input.KEY_F]                = Gdk.Key.f;
        keymap[Linux.Input.KEY_G]                = Gdk.Key.g;
        keymap[Linux.Input.KEY_H]                = Gdk.Key.h;
        keymap[Linux.Input.KEY_J]                = Gdk.Key.j;
        keymap[Linux.Input.KEY_K]                = Gdk.Key.k;
        keymap[Linux.Input.KEY_L]                = Gdk.Key.l;
        keymap[Linux.Input.KEY_SEMICOLON]        = Gdk.Key.semicolon;
        keymap[Linux.Input.KEY_APOSTROPHE]       = Gdk.Key.apostrophe;
        keymap[Linux.Input.KEY_BACKSLASH]        = Gdk.Key.backslash;

        keymap[Linux.Input.KEY_LEFTSHIFT]        = Gdk.Key.Shift_L;
        keymap[Linux.Input.KEY_Z]                = Gdk.Key.z;
        keymap[Linux.Input.KEY_X]                = Gdk.Key.x;
        keymap[Linux.Input.KEY_C]                = Gdk.Key.c;
        keymap[Linux.Input.KEY_V]                = Gdk.Key.v;
        keymap[Linux.Input.KEY_B]                = Gdk.Key.b;
        keymap[Linux.Input.KEY_N]                = Gdk.Key.n;
        keymap[Linux.Input.KEY_M]                = Gdk.Key.m;
        keymap[Linux.Input.KEY_COMMA]            = Gdk.Key.comma;
        keymap[Linux.Input.KEY_DOT]              = Gdk.Key.period;
        keymap[Linux.Input.KEY_SLASH]            = Gdk.Key.slash;
        keymap[Linux.Input.KEY_RIGHTSHIFT]       = Gdk.Key.Shift_R;

        keymap[Linux.Input.KEY_LEFTCTRL]         = Gdk.Key.Control_L;
        keymap[Linux.Input.KEY_LEFTMETA]         = Gdk.Key.Super_L;
        keymap[Linux.Input.KEY_LEFTALT]          = Gdk.Key.Alt_L;
        keymap[Linux.Input.KEY_SPACE]            = Gdk.Key.space;
        keymap[Linux.Input.KEY_RIGHTALT]         = Gdk.Key.Alt_R;
        keymap[Linux.Input.KEY_RIGHTMETA]        = Gdk.Key.Super_R;
        keymap[Linux.Input.KEY_RIGHTCTRL]        = Gdk.Key.Control_R;
        keymap[Linux.Input.KEY_COMPOSE]          = Gdk.Key.Menu; // Huh?

        keymap[Linux.Input.KEY_ZENKAKUHANKAKU]   = Gdk.Key.Zenkaku_Hankaku;
        keymap[Linux.Input.KEY_RO]               = Gdk.Key.Romaji;
        keymap[Linux.Input.KEY_KATAKANA]         = Gdk.Key.Katakana;
        keymap[Linux.Input.KEY_HIRAGANA]         = Gdk.Key.Hiragana;
        keymap[Linux.Input.KEY_HENKAN]           = Gdk.Key.Henkan;
        keymap[Linux.Input.KEY_KATAKANAHIRAGANA] = Gdk.Key.Hiragana_Katakana;
        keymap[Linux.Input.KEY_MUHENKAN]         = Gdk.Key.Muhenkan;

        keymap[Linux.Input.KEY_HANGUEL]          = Gdk.Key.Hangul;
        keymap[Linux.Input.KEY_HANJA]            = Gdk.Key.Hangul_Hanja;
        keymap[Linux.Input.KEY_YEN]              = Gdk.Key.yen;

        keymap[Linux.Input.KEY_SYSRQ]            = Gdk.Key.Sys_Req;
        keymap[Linux.Input.KEY_LINEFEED]         = Gdk.Key.Linefeed;
        keymap[Linux.Input.KEY_PRINT]            = Gdk.Key.Print;
        keymap[Linux.Input.KEY_SCROLLLOCK]       = Gdk.Key.Scroll_Lock;
        keymap[Linux.Input.KEY_PAUSE]            = Gdk.Key.Pause;
        keymap[Linux.Input.KEY_BREAK]            = Gdk.Key.Break;

        keymap[Linux.Input.KEY_PAGEUP]           = Gdk.Key.Page_Up;
        keymap[Linux.Input.KEY_PAGEDOWN]         = Gdk.Key.Page_Down;
        keymap[Linux.Input.KEY_HOME]             = Gdk.Key.Home;
        keymap[Linux.Input.KEY_END]              = Gdk.Key.End;
        keymap[Linux.Input.KEY_INSERT]           = Gdk.Key.Insert;
        keymap[Linux.Input.KEY_DELETE]           = Gdk.Key.Delete;

        keymap[Linux.Input.KEY_UP]               = Gdk.Key.Up;
        keymap[Linux.Input.KEY_DOWN]             = Gdk.Key.Down;
        keymap[Linux.Input.KEY_LEFT]             = Gdk.Key.Left;
        keymap[Linux.Input.KEY_RIGHT]            = Gdk.Key.Right;

        keymap[Linux.Input.KEY_NUMLOCK]          = Gdk.Key.Num_Lock;
        keymap[Linux.Input.KEY_KP0]              = Gdk.Key.KP_0;
        keymap[Linux.Input.KEY_KP1]              = Gdk.Key.KP_1;
        keymap[Linux.Input.KEY_KP2]              = Gdk.Key.KP_2;
        keymap[Linux.Input.KEY_KP3]              = Gdk.Key.KP_3;
        keymap[Linux.Input.KEY_KP4]              = Gdk.Key.KP_4;
        keymap[Linux.Input.KEY_KP5]              = Gdk.Key.KP_5;
        keymap[Linux.Input.KEY_KP6]              = Gdk.Key.KP_6;
        keymap[Linux.Input.KEY_KP7]              = Gdk.Key.KP_7;
        keymap[Linux.Input.KEY_KP8]              = Gdk.Key.KP_8;
        keymap[Linux.Input.KEY_KP9]              = Gdk.Key.KP_9;
        keymap[Linux.Input.KEY_KPDOT]            = Gdk.Key.KP_Decimal;
        keymap[Linux.Input.KEY_KPENTER]          = Gdk.Key.KP_Enter;
        keymap[Linux.Input.KEY_KPPLUS]           = Gdk.Key.KP_Add;
        keymap[Linux.Input.KEY_KPMINUS]          = Gdk.Key.KP_Subtract;
        keymap[Linux.Input.KEY_KPASTERISK]       = Gdk.Key.KP_Multiply;
        keymap[Linux.Input.KEY_KPSLASH]          = Gdk.Key.KP_Divide;
        keymap[Linux.Input.KEY_KPEQUAL]          = Gdk.Key.KP_Equal;
    }
}
