// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyAdvanceRunnerDelegate : RunnerDelegate {
    public override int map_key_to_button (int keycode) {
        switch (keycode) {
        case Linux.Input.KEY_UP:
            return Hs.GameBoyButton.UP;
        case Linux.Input.KEY_DOWN:
            return Hs.GameBoyButton.DOWN;
        case Linux.Input.KEY_LEFT:
            return Hs.GameBoyButton.LEFT;
        case Linux.Input.KEY_RIGHT:
            return Hs.GameBoyButton.RIGHT;
        case Linux.Input.KEY_D:
            return Hs.GameBoyButton.A;
        case Linux.Input.KEY_S:
            return Hs.GameBoyButton.B;
        case Linux.Input.KEY_ENTER:
            return Hs.GameBoyButton.START;
        case Linux.Input.KEY_BACKSPACE:
            return Hs.GameBoyButton.SELECT;
        }

        return -1;
    }
}
