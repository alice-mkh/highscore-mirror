// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Sg1000RunnerDelegate : RunnerDelegate {
    public override int map_key_to_button (int keycode) {
        switch (keycode) {
        case Linux.Input.KEY_UP:
            return Hs.Sg1000Button.UP;
        case Linux.Input.KEY_DOWN:
            return Hs.Sg1000Button.DOWN;
        case Linux.Input.KEY_LEFT:
            return Hs.Sg1000Button.LEFT;
        case Linux.Input.KEY_RIGHT:
            return Hs.Sg1000Button.RIGHT;
        case Linux.Input.KEY_D:
            return Hs.Sg1000Button.TWO;
        case Linux.Input.KEY_S:
            return Hs.Sg1000Button.ONE;
        case Linux.Input.KEY_ENTER:
            return Hs.Sg1000Button.START;
        }

        return -1;
    }
}
