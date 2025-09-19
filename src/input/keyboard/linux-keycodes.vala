// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.LinuxKeycodes {
    private HashTable<uint, Keyboard.Key>? keymap;

    public Keyboard.Key get_key (uint keycode) throws Keyboard.KeyError {
        ensure ();

        if (!(keycode in keymap))
            throw new Keyboard.KeyError.UNKNOWN_KEY ("Unknown keycode: %u", keycode);

        return keymap[keycode];
    }

    private void ensure () {
        if (keymap != null)
            return;

        keymap = new HashTable<uint, Keyboard.Key> (direct_hash, direct_equal);

        keymap[Linux.Input.KEY_ESC]              = ESCAPE;

        // F-keys
        keymap[Linux.Input.KEY_F1]               = F1;
        keymap[Linux.Input.KEY_F2]               = F2;
        keymap[Linux.Input.KEY_F3]               = F3;
        keymap[Linux.Input.KEY_F4]               = F4;
        keymap[Linux.Input.KEY_F5]               = F5;
        keymap[Linux.Input.KEY_F6]               = F6;
        keymap[Linux.Input.KEY_F7]               = F7;
        keymap[Linux.Input.KEY_F8]               = F8;
        keymap[Linux.Input.KEY_F9]               = F9;
        keymap[Linux.Input.KEY_F10]              = F10;
        keymap[Linux.Input.KEY_F11]              = F11;
        keymap[Linux.Input.KEY_F12]              = F12;
        keymap[Linux.Input.KEY_F13]              = F13;
        keymap[Linux.Input.KEY_F14]              = F14;
        keymap[Linux.Input.KEY_F15]              = F15;
        keymap[Linux.Input.KEY_F16]              = F16;
        keymap[Linux.Input.KEY_F17]              = F17;
        keymap[Linux.Input.KEY_F18]              = F18;
        keymap[Linux.Input.KEY_F19]              = F19;
        keymap[Linux.Input.KEY_F20]              = F20;
        keymap[Linux.Input.KEY_F21]              = F21;
        keymap[Linux.Input.KEY_F22]              = F22;
        keymap[Linux.Input.KEY_F23]              = F23;
        keymap[Linux.Input.KEY_F24]              = F24;

        // Digit row
        keymap[Linux.Input.KEY_GRAVE]            = GRAVE;
        keymap[Linux.Input.KEY_0]                = @0;
        keymap[Linux.Input.KEY_1]                = @1;
        keymap[Linux.Input.KEY_2]                = @2;
        keymap[Linux.Input.KEY_3]                = @3;
        keymap[Linux.Input.KEY_4]                = @4;
        keymap[Linux.Input.KEY_5]                = @5;
        keymap[Linux.Input.KEY_6]                = @6;
        keymap[Linux.Input.KEY_7]                = @7;
        keymap[Linux.Input.KEY_8]                = @8;
        keymap[Linux.Input.KEY_9]                = @9;
        keymap[Linux.Input.KEY_MINUS]            = MINUS;
        keymap[Linux.Input.KEY_EQUAL]            = EQUAL;
        keymap[Linux.Input.KEY_BACKSPACE]        = BACKSPACE;

        // Top row
        keymap[Linux.Input.KEY_TAB]              = TAB;
        keymap[Linux.Input.KEY_Q]                = Q;
        keymap[Linux.Input.KEY_W]                = W;
        keymap[Linux.Input.KEY_E]                = E;
        keymap[Linux.Input.KEY_R]                = R;
        keymap[Linux.Input.KEY_T]                = T;
        keymap[Linux.Input.KEY_Y]                = Y;
        keymap[Linux.Input.KEY_U]                = U;
        keymap[Linux.Input.KEY_I]                = I;
        keymap[Linux.Input.KEY_O]                = O;
        keymap[Linux.Input.KEY_P]                = P;
        keymap[Linux.Input.KEY_LEFTBRACE]        = LEFT_BRACKET;
        keymap[Linux.Input.KEY_RIGHTBRACE]       = RIGHT_BRACKET;
        keymap[Linux.Input.KEY_ENTER]            = ENTER;

        // Middle row
        keymap[Linux.Input.KEY_CAPSLOCK]         = CAPS_LOCK;
        keymap[Linux.Input.KEY_A]                = A;
        keymap[Linux.Input.KEY_S]                = S;
        keymap[Linux.Input.KEY_D]                = D;
        keymap[Linux.Input.KEY_F]                = F;
        keymap[Linux.Input.KEY_G]                = G;
        keymap[Linux.Input.KEY_H]                = H;
        keymap[Linux.Input.KEY_J]                = J;
        keymap[Linux.Input.KEY_K]                = K;
        keymap[Linux.Input.KEY_L]                = L;
        keymap[Linux.Input.KEY_SEMICOLON]        = SEMICOLON;
        keymap[Linux.Input.KEY_APOSTROPHE]       = APOSTROPHE;
        keymap[Linux.Input.KEY_BACKSLASH]        = BACKSLASH;

        // Bottom row
        keymap[Linux.Input.KEY_LEFTSHIFT]        = LEFT_SHIFT;
        keymap[Linux.Input.KEY_102ND]            = ISO_BACKSLASH;
        keymap[Linux.Input.KEY_Z]                = Z;
        keymap[Linux.Input.KEY_X]                = X;
        keymap[Linux.Input.KEY_C]                = C;
        keymap[Linux.Input.KEY_V]                = V;
        keymap[Linux.Input.KEY_B]                = B;
        keymap[Linux.Input.KEY_N]                = N;
        keymap[Linux.Input.KEY_M]                = M;
        keymap[Linux.Input.KEY_COMMA]            = COMMA;
        keymap[Linux.Input.KEY_DOT]              = PERIOD;
        keymap[Linux.Input.KEY_SLASH]            = SLASH;
        keymap[Linux.Input.KEY_RIGHTSHIFT]       = RIGHT_SHIFT;

        // Spacebar row
        keymap[Linux.Input.KEY_LEFTCTRL]         = LEFT_CTRL;
        keymap[Linux.Input.KEY_LEFTMETA]         = LEFT_SUPER;
        keymap[Linux.Input.KEY_LEFTALT]          = LEFT_ALT;
        keymap[Linux.Input.KEY_SPACE]            = SPACE;
        keymap[Linux.Input.KEY_RIGHTALT]         = RIGHT_ALT;
        keymap[Linux.Input.KEY_RIGHTMETA]        = RIGHT_SUPER;
        keymap[Linux.Input.KEY_RIGHTCTRL]        = RIGHT_CTRL;
        keymap[Linux.Input.KEY_COMPOSE]          = MENU; // Huh?

        // JIS (Japanese) keys
        keymap[Linux.Input.KEY_ZENKAKUHANKAKU]   = ZENKAKU_HANKAKU;
        keymap[Linux.Input.KEY_RO]               = ROMAJI;
        keymap[Linux.Input.KEY_KATAKANA]         = KATAKANA;
        keymap[Linux.Input.KEY_HIRAGANA]         = HIRAGANA;
        keymap[Linux.Input.KEY_KATAKANAHIRAGANA] = HIRAGANA_KATAKANA;
        keymap[Linux.Input.KEY_HENKAN]           = HENKAN;
        keymap[Linux.Input.KEY_MUHENKAN]         = MUHENKAN;
        keymap[Linux.Input.KEY_YEN]              = YEN;

        // Korean keys
        keymap[Linux.Input.KEY_HANGUEL]          = HANGUL;
        keymap[Linux.Input.KEY_HANJA]            = HANJA;

        // System (top row)
        keymap[Linux.Input.KEY_SYSRQ]            = SYSRQ;
        keymap[Linux.Input.KEY_LINEFEED]         = LINEFEED;
        keymap[Linux.Input.KEY_PRINT]            = PRINT_SCREEN;
        keymap[Linux.Input.KEY_SCROLLLOCK]       = SCROLL_LOCK;
        keymap[Linux.Input.KEY_PAUSE]            = PAUSE;
        keymap[Linux.Input.KEY_BREAK]            = BREAK;

        // System (6-block)
        keymap[Linux.Input.KEY_PAGEUP]           = PAGE_UP;
        keymap[Linux.Input.KEY_PAGEDOWN]         = PAGE_DOWN;
        keymap[Linux.Input.KEY_HOME]             = HOME;
        keymap[Linux.Input.KEY_END]              = END;
        keymap[Linux.Input.KEY_INSERT]           = INSERT;
        keymap[Linux.Input.KEY_DELETE]           = DELETE;

        // Arrows
        keymap[Linux.Input.KEY_UP]               = UP;
        keymap[Linux.Input.KEY_DOWN]             = DOWN;
        keymap[Linux.Input.KEY_LEFT]             = LEFT;
        keymap[Linux.Input.KEY_RIGHT]            = RIGHT;

        // Keypad
        keymap[Linux.Input.KEY_NUMLOCK]          = NUM_LOCK;
        keymap[Linux.Input.KEY_KP0]              = KP_0;
        keymap[Linux.Input.KEY_KP1]              = KP_1;
        keymap[Linux.Input.KEY_KP2]              = KP_2;
        keymap[Linux.Input.KEY_KP3]              = KP_3;
        keymap[Linux.Input.KEY_KP4]              = KP_4;
        keymap[Linux.Input.KEY_KP5]              = KP_5;
        keymap[Linux.Input.KEY_KP6]              = KP_6;
        keymap[Linux.Input.KEY_KP7]              = KP_7;
        keymap[Linux.Input.KEY_KP8]              = KP_8;
        keymap[Linux.Input.KEY_KP9]              = KP_9;
        keymap[Linux.Input.KEY_KPDOT]            = KP_DOT;
        keymap[Linux.Input.KEY_KPENTER]          = KP_ENTER;
        keymap[Linux.Input.KEY_KPPLUS]           = KP_PLUS;
        keymap[Linux.Input.KEY_KPMINUS]          = KP_MINUS;
        keymap[Linux.Input.KEY_KPASTERISK]       = KP_ASTERISK;
        keymap[Linux.Input.KEY_KPSLASH]          = KP_SLASH;
        keymap[Linux.Input.KEY_KPEQUAL]          = KP_EQUAL;
    }
}
