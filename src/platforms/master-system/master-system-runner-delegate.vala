// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.MasterSystemRunnerDelegate : RunnerDelegate {
    public override int map_key_to_button (int keycode) {
        switch (keycode) {
        case Linux.Input.KEY_UP:
            return Hs.MasterSystemButton.UP;
        case Linux.Input.KEY_DOWN:
            return Hs.MasterSystemButton.DOWN;
        case Linux.Input.KEY_LEFT:
            return Hs.MasterSystemButton.LEFT;
        case Linux.Input.KEY_RIGHT:
            return Hs.MasterSystemButton.RIGHT;
        case Linux.Input.KEY_D:
            return Hs.MasterSystemButton.TWO;
        case Linux.Input.KEY_S:
            return Hs.MasterSystemButton.ONE;
        case Linux.Input.KEY_ENTER:
            return Hs.MasterSystemButton.START;
        }

        return -1;
    }
}
