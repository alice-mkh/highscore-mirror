// This file is part of Highscore. License: GPL-3.0-or-later

internal abstract class Highscore.PlatformServer : Object {
    public Runner runner { get; construct; }

    protected Hs.Core core {
        get { return runner.core; }
    }
}
