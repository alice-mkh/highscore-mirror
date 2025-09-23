// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NintendoDs.Platform : Highscore.Platform {
    construct {
        platform = NINTENDO_DS;
        id = "nintendo-ds";
        name = _("Nintendo DS");
        icon_name = "platform-nintendo-ds-symbolic";

        set_mime_types ({ "application/x-nintendo-ds-rom" });
        set_extensions ({ "nds" });

        filter_categories = HANDHELD;

        screen_set_type = typeof (ScreenSet);

        add_color_correction_preference (new ColorCorrectionPreference (
            this,
            "color-correction-mode",
            null,
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
