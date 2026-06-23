// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.RunnerProcess : Object {
    private static string runner_path_override;

    public signal void stopped (string? error);

    public RunnerProxy proxy { get; private set; }
    public bool running { get; private set; }

    private HashTable<Hs.Platform, Object> platform_proxies;

    private Subprocess process;
    private DBusConnection connection;
    private Cancellable cancellable;
    private string filename;
    private Hs.Platform platform;
    private string game_title;

    public RunnerProcess (string game_title, string filename, Hs.Platform platform) {
        this.game_title = game_title;
        this.filename = filename;
        this.platform = platform;

        platform_proxies = new HashTable<Hs.Platform, Object> (direct_hash, direct_equal);
    }

    ~RunnerProcess () {
        assert (!running);
    }

    private SocketConnection? create_connection (SubprocessLauncher launcher, int subprocess_fd) throws Error {
        int sv[2];
        if (Posix.socketpair (Posix.AF_UNIX, Posix.SOCK_STREAM, 0, sv) != 0)
            return null;

        Unix.set_fd_nonblocking (sv[0], true);
        Unix.set_fd_nonblocking (sv[1], true);

        launcher.take_fd (sv[1], subprocess_fd);

        var socket = new Socket.from_fd (sv[0]);
        var conn = SocketConnection.factory_create_connection (socket);

        if (conn != null)
            assert (conn is UnixConnection);

        return conn;
    }

    private async void wait_for_errors () {
        bool success = false;
        string message = null;

        try {
            success = yield process.wait_check_async (cancellable);
        } catch (Error e) {
            if (e.domain == IOError.quark () && e.code == IOError.CANCELLED) {
                success = true;

            } else {
                message = e.message;
            }
        }

        platform_proxies.remove_all ();
        proxy = null;
        connection = null;
        cancellable = null;
        running = false;

        if (success) {
            stopped (null);
            return;
        }

        warning ("Subprocess stopped unexpectedly: %s", message);
        stopped (message);

        process.force_exit ();
        process = null;
    }

    public async void start () throws Error requires (!running) {
        var launcher = new SubprocessLauncher (NONE);
        var conn = create_connection (launcher, 3);

        if (runner_path_override == null)
            runner_path_override = Environment.get_variable ("HIGHSCORE_RUNNER");

        var path = runner_path_override ?? Config.RUNNER_PATH;

        string[] args = {};

        if (VALGRIND in Debug.get_flags ())
            args += "valgrind";

        args += path;
        args += game_title;
        args += filename;
        args += platform.get_name ();

        process = launcher.spawnv (args);

        connection = yield new DBusConnection (
            conn, null,
            DELAY_MESSAGE_PROCESSING |
            AUTHENTICATION_CLIENT
        );
        connection.start_message_processing ();

        cancellable = new Cancellable ();
        wait_for_errors.begin ();

        proxy = yield connection.get_proxy<RunnerProxy> (
            null,
            "/app/drey/Highscore/Runner",
            DO_NOT_LOAD_PROPERTIES
        );

        platform_proxies[platform] = yield create_platform_proxy (platform);

        var last_platform = platform;
        while (true) {
            var base_platform = last_platform.get_base_platform ();
            if (base_platform == last_platform)
                break;

            platform_proxies[base_platform] = yield create_platform_proxy (
                base_platform
            );

            last_platform = base_platform;
        }

        var guest_platform = platform.get_guest_platform ();
        if (guest_platform != UNKNOWN && !(guest_platform in platform_proxies)) {
            platform_proxies[guest_platform] = yield create_platform_proxy (
                guest_platform
            );
        }

        running = true;
    }

    private async Object? create_platform_proxy (Hs.Platform platform) throws Error {
        var register = PlatformRegister.get_instance ();
        var p = register.get_platform (platform);
        var name = platform.get_name ();

        return yield p.create_proxy (
            connection, @"/app/drey/Highscore/Runner/$name"
        );
    }

    public Object? get_platform_proxy (Hs.Platform platform) {
        if (platform in platform_proxies)
            return platform_proxies[platform];

        return null;
    }

    public async void stop () throws Error requires (running) {
        cancellable.cancel ();

        yield proxy.stop ();

        if (connection != null)
            yield connection.close ();

        process.force_exit ();
        process = null;

        cancellable = null;
        running = false;
    }
}
