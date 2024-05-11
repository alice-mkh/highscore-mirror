// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GamepadManager : Object {
    public signal void gamepad_added (Gamepad gamepad);
    public signal void gamepad_removed (Gamepad gamepad);

    private static GamepadManager instance;

    private Manette.Monitor monitor;

    private ListStore gamepads;
    private HashTable<Manette.Device, Gamepad> gamepad_mapping;

    public Gamepad? main_gamepad { get; private set; }

    construct {
        monitor = new Manette.Monitor ();

        gamepads = new ListStore (typeof (Gamepad));
        gamepad_mapping = new HashTable<Manette.Device, Gamepad> (direct_hash, direct_equal);

        var iterator = monitor.iterate ();
        Manette.Device device = null;

        while (iterator.next (out device))
            add_gamepad (device);

        monitor.device_connected.connect (add_gamepad);
        monitor.device_disconnected.connect (remove_gamepad);
    }

    public static GamepadManager get_instance () {
        if (instance == null)
            instance = new GamepadManager ();

        return instance;
    }

    private void add_gamepad (Manette.Device device) {
        var gamepad = new Gamepad (device.get_guid ());
        gamepad.connect_device (device);

        gamepads.append (gamepad);
        gamepad_mapping[device] = gamepad;

        gamepad_added (gamepad);

        if (main_gamepad == null)
            main_gamepad = gamepad;
    }

    private void remove_gamepad (Manette.Device device) {
        var gamepad = gamepad_mapping[device];

        gamepad.disconnect_device ();

        uint index;
        assert (gamepads.find (gamepad, out index));
        gamepads.remove (index);
        gamepad_mapping.remove (device);

        gamepad_removed (gamepad);

        if (main_gamepad == gamepad) {
            if (gamepads.n_items > 0)
                gamepad = gamepads.get_item (0) as Gamepad;
            else
                gamepad = null;
        }
    }

    public ListStore get_connected_gamepads () {
        return gamepads;
    }
}
