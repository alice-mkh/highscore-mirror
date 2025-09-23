// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaSaturn.Platform : Highscore.Platform {
    construct {
        platform = SEGA_SATURN;
        id = "sega-saturn";
        name = _("Sega Saturn");
        icon_name = "platform-sega-saturn-symbolic";

        set_mime_types ({ "application/x-cue" });
        set_extensions ({ "bin+cue" });

        filter_categories = CONSOLE;

        controls_type = typeof (Controls);
        firmware_list_type = typeof (FirmwareList);
        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        properties_type = typeof (Properties);
        runner_delegate_type = typeof (RunnerDelegate);
    }
}
