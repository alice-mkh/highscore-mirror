// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "org.sigxcpu.Feedback.Haptic")]
public interface Highscore.FeedbackdHapticProxy : Object {
    public abstract async bool vibrate (
        string appid,
        [DBus (signature = "sa(du)")] Variant pattern
    ) throws Error;
}

public class Highscore.FeedbackdRumble : Object {
    private static FeedbackdRumble instance;

    public bool available { get; private set; }

    private FeedbackdHapticProxy proxy;

    private FeedbackdRumble () {}

    public async void start () {
        try {
            proxy = yield Bus.get_proxy<FeedbackdHapticProxy> (
                SESSION, "org.sigxcpu.Feedback", "/org/sigxcpu/Feedback"
            );
            available = true;
        } catch (Error e) {
            available = false;
        }
    }

    public async bool rumble (double magnitude, uint32 duration) {
        var child_type = new VariantType.tuple ({
            VariantType.DOUBLE, VariantType.UINT32
        });
        Variant[] children = {};

        children += new Variant ("(du)", magnitude, duration);

        var pattern = new Variant.array (child_type, children);

        try {
            return yield proxy.vibrate (Config.APPLICATION_ID, pattern);
        } catch (Error e) {
            warning ("Failed to rumble: %s", e.message);
            return false;
        }
    }

    public static FeedbackdRumble get_instance () {
        if (instance == null)
            instance = new FeedbackdRumble ();

        return instance;
    }
}
