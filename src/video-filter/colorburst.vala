// This file is part of Highscore. License: GPL-3.0-or-later

internal struct Highscore.Colorburst {
    double cycle_length;
    double line_offset;
    double frame_offset;

    public bool is_grayscale () {
        return cycle_length < -0.25;
    }

#if APP
    // For older snapshots that only have legacy colorburst phase
    // Doesn't have to be accurate, just something that looks reasonable
    public static Colorburst get_fallback (ScreenSet screen_set, Hs.Region region, int phase, int width) {
        var platform = screen_set.get_filter_platform ();
        bool is_pal = region == PAL;

        double w = width;

        if (platform == PC_ENGINE && width == 341)
            w += 1.0 / 3.0;

        if (phase < 0)
            return { -1, 0, 0 };

        switch (platform) {
            case ATARI_2600:
                return { 1, 0, 0 };

            case ATARI_7800:
                return { is_pal ? 1.6 : 2, 0, 0 };

            case MASTER_SYSTEM:
            case SG1000:
                return { is_pal ? 1.2 : 1.5, 0, is_pal ? 0 : -1.0 / 6.0 + phase };

            case MEGA_DRIVE:
            case MEGA_DRIVE_32X:
                return { w * 3.0 / (is_pal ? 640.0 : 512.0), 0, 0.25 + phase };

            case SEGA_SATURN:
                return { w * 3.0 / (is_pal ? 640.0 : 512.0), 0.5, phase / 2.0 };

            case NES:
            case SUPER_NES:
                if (is_pal)
                    return { w * 3.0 / 640.0, 1.0 / 6.0, 0.0 };
                else
                    return { w * 3.0 / 512.0, 1.0 / 3.0, phase / 3.0 };

            case NINTENDO_64:
            case PC_ENGINE:
            case PLAYSTATION:
                if (is_pal)
                    return { w * 3.0 / (is_pal ? 640.0 : 512.0), 0.5, phase / -4.0 };
                else
                    return { w * 3.0 / (is_pal ? 640.0 : 512.0), -0.5, 0.25 - phase / 2.0 };

            default:
                return { -1, 0, 0 };
        }
    }
#endif
}
