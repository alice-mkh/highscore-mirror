// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/general/volume-row.ui")]
internal class Highscore.VolumeRow : SliderRow {
    public double volume { get; set; }
    public bool mute { get; set; }

    private int block_value_changed;
    private int block_volume_changed;

    construct {
        volume_changed_cb ();
    }

    [GtkCallback]
    private void volume_changed_cb () {
        if (block_volume_changed > 0)
            return;

        block_value_changed++;
        adjustment.value = mute ? 0 : Math.pow (volume, 1.0 / 3.0);
        block_value_changed--;
    }

    [GtkCallback]
    private void value_changed_cb () {
        if (block_value_changed > 0)
            return;

        block_volume_changed++;

        if (mute)
            mute = false;

        double val = adjustment.value;
        volume = val * val * val;

        block_volume_changed--;
    }

    [GtkCallback]
    private string get_mute_icon (bool muted) {
        return muted ? "audio-volume-muted-symbolic" : "audio-volume-low-symbolic";
    }

    [GtkCallback]
    private void toggle_mute_cb () {
        mute = !mute;
    }
}
