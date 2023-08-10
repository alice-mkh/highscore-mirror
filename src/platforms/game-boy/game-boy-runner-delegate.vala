// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyRunnerDelegate : RunnerDelegate {
    public override int map_key_to_button (int keycode) {
        switch (keycode) {
        case Linux.Input.KEY_UP:
            return Hs.GameBoyAdvanceButton.UP;
        case Linux.Input.KEY_DOWN:
            return Hs.GameBoyAdvanceButton.DOWN;
        case Linux.Input.KEY_LEFT:
            return Hs.GameBoyAdvanceButton.LEFT;
        case Linux.Input.KEY_RIGHT:
            return Hs.GameBoyAdvanceButton.RIGHT;
        case Linux.Input.KEY_D:
            return Hs.GameBoyAdvanceButton.A;
        case Linux.Input.KEY_S:
            return Hs.GameBoyAdvanceButton.B;
        case Linux.Input.KEY_Q:
            return Hs.GameBoyAdvanceButton.L;
        case Linux.Input.KEY_E:
            return Hs.GameBoyAdvanceButton.R;
        case Linux.Input.KEY_ENTER:
            return Hs.GameBoyAdvanceButton.START;
        case Linux.Input.KEY_BACKSPACE:
            return Hs.GameBoyAdvanceButton.SELECT;
        }

        return -1;
    }
}
