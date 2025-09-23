// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.AtariLynx.Platform : Highscore.Platform {
    construct {
        platform = ATARI_LYNX;
        id = "atari-lynx";
        name = _("Atari Lynx");
        icon_name = "platform-atari-lynx-symbolic";

        set_mime_types ({ "application/x-atari-lynx-rom" });
        set_extensions ({ "lnx" });

        filter_categories = HANDHELD;

        controls_type = typeof (Controls);
        firmware_list_type = typeof (FirmwareList);
        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        runner_delegate_type = typeof (RunnerDelegate);
        screen_set_type = typeof (ScreenSet);
    }
}
