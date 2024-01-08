// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore {
#if RUNNER_PROCESS
    public uint register_platform_server (Runner runner, Hs.Platform platform, DBusConnection connection, string path) throws Error {
        var name = platform.get_name ();
        var core = runner.core;

        switch (platform) {
            case ATARI_2600:
                var server = Object.new (typeof (Atari2600Server), runner: runner, core: core, null) as Atari2600Server;
                return connection.register_object<Atari2600Server> (
                    @"$path$name", server
                );
            case ATARI_7800:
                var server = Object.new (typeof (Atari7800Server), runner: runner, core: core, null) as Atari7800Server;
                return connection.register_object<Atari7800Server> (
                    @"$path$name", server
                );
            case FAMICOM_DISK_SYSTEM:
                var server = Object.new (typeof (FdsServer), runner: runner, core: core, null) as FdsServer;
                return connection.register_object<FdsServer> (
                    @"$path$name", server
                );
            case GAME_BOY:
                var server = Object.new (typeof (GameBoyServer), runner: runner, core: core, null) as GameBoyServer;
                return connection.register_object<GameBoyServer> (
                    @"$path$name", server
                );
            case NES:
                var server = Object.new (typeof (NesServer), runner: runner, core: core, null) as NesServer;
                return connection.register_object<NesServer> (
                    @"$path$name", server
                );
            case NINTENDO_64:
                var server = Object.new (typeof (Nintendo64Server), runner: runner, core: core, null) as Nintendo64Server;
                return connection.register_object<Nintendo64Server> (
                    @"$path$name", server
                );
            case PC_ENGINE_CD:
                var server = Object.new (typeof (PcEngineCdServer), runner: runner, core: core, null) as PcEngineCdServer;
                return connection.register_object<PcEngineCdServer> (
                    @"$path$name", server
                );
            default:
                return 0;
        }
    }
#endif

#if UI_PROCESS
    public async Object? create_platform_proxy (Hs.Platform platform, DBusConnection connection, string path) throws Error {
        var name = platform.get_name ();

        switch (platform) {
            case ATARI_2600:
                return yield connection.get_proxy<Atari2600Proxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            case ATARI_7800:
                return yield connection.get_proxy<Atari7800Proxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            case FAMICOM_DISK_SYSTEM:
                return yield connection.get_proxy<FdsProxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            case GAME_BOY:
                return yield connection.get_proxy<GameBoyProxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            case NES:
                return yield connection.get_proxy<NesProxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            case NINTENDO_64:
                return yield connection.get_proxy<Nintendo64Proxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            case PC_ENGINE_CD:
                return yield connection.get_proxy<PcEngineCdProxy> (
                    null, @"$path$name", DO_NOT_LOAD_PROPERTIES
                );
            default:
                return null;
        }
    }
#endif
}
