// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameGearRunnerDelegate : RunnerDelegate {
    public override int map_key_to_button (int keycode) {
        switch (keycode) {
        case Linux.Input.KEY_UP:
            return Hs.GameGearButton.UP;
        case Linux.Input.KEY_DOWN:
            return Hs.GameGearButton.DOWN;
        case Linux.Input.KEY_LEFT:
            return Hs.GameGearButton.LEFT;
        case Linux.Input.KEY_RIGHT:
            return Hs.GameGearButton.RIGHT;
        case Linux.Input.KEY_D:
            return Hs.GameGearButton.TWO;
        case Linux.Input.KEY_S:
            return Hs.GameGearButton.ONE;
        case Linux.Input.KEY_ENTER:
            return Hs.GameGearButton.START;
        }

        return -1;
    }
}
