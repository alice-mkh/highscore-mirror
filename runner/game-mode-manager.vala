// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameModeManager : Object {
    private static GameModeManager instance;

    private bool active;
    private bool pending_active;
    private Mutex active_mutex;

    private Thread<void>? thread;
    private Mutex thread_mutex;

    private bool in_destruction;
    private Mutex destruction_mutex;

    protected GameModeManager () {}

    ~GameModeManager () {
        destruction_mutex.lock ();
        in_destruction = true;
        destruction_mutex.unlock ();

        thread_mutex.lock ();

        if (thread != null)
            thread.join ();

        thread_mutex.unlock ();
    }

    private bool start_gamemode () {
        if (GameMode.request_start () < 0) {
            warning ("Failed to start GameMode: %s", GameMode.error_string ());
            return false;
        }

        debug ("Started GameMode");
        return true;
    }

    private bool stop_gamemode () {
        if (GameMode.request_end () < 0) {
            warning ("Failed to stop GameMode: %s", GameMode.error_string ());
            return false;
        }

        debug ("Stopped GameMode");
        return true;
    }

    private void run_gamemode_thread () {
        while (true) {
            active_mutex.lock ();

            bool pending = pending_active;

            if (active == pending) {
                active_mutex.unlock ();
                break;
            }

            active_mutex.unlock ();

            bool ret = pending ? start_gamemode () : stop_gamemode ();

            if (!ret)
                break;

            active_mutex.lock ();
            active = pending;
            active_mutex.unlock ();
        }

        destruction_mutex.lock ();
        bool in_destruction = this.in_destruction;
        destruction_mutex.unlock ();

        if (in_destruction)
            return;

        thread_mutex.lock ();
        thread = null;
        thread_mutex.unlock ();
    }

    private void maybe_start_thread () {
        thread_mutex.lock ();

        if (thread != null) {
            thread_mutex.unlock ();
            return;
        }

        thread = new Thread<void> (null, run_gamemode_thread);
        thread_mutex.unlock ();
    }

    public void start () {
        active_mutex.lock ();
        pending_active = true;
        active_mutex.unlock ();

        maybe_start_thread ();
    }

    public void stop () {
        active_mutex.lock ();
        pending_active = false;
        active_mutex.unlock ();

        maybe_start_thread ();
    }

    public static GameModeManager get_instance () {
        if (instance == null)
            instance = new GameModeManager ();

        return instance;
    }
}
