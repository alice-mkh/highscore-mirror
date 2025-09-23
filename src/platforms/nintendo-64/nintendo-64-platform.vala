// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nintendo64.Platform : Highscore.Platform {
    construct {
        platform = NINTENDO_64;
        id = "nintendo-64";
        name = _("Nintendo 64");
        icon_name = "platform-nintendo-64-symbolic";

        set_mime_types ({ "application/x-n64-rom" });
        set_extensions ({ "n64", "z64", "v64" });

        filter_categories = CONSOLE;

        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        performance_group_type = typeof (PerformanceGroup);
        properties_type = typeof (Properties);
        runner_delegate_type = typeof (RunnerDelegate);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }
}
