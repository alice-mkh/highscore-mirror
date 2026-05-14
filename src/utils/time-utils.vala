// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.TimeUtils {
    public string format_time_span (TimeSpan time_span) {
        if (time_span == 0)
            return _("Never");

        // 1 second - 59 seconds
        if (time_span < TimeSpan.MINUTE)
            return _("Less than a minute");

        // 1 minute - 59 minutes
        if (time_span < TimeSpan.HOUR) {
            ulong minutes = (ulong) Math.round ((double) time_span / (double) TimeSpan.MINUTE);

            // Translators: time interval, %lu represents the number of minutes
            return ngettext ("%lu minute", "%lu minutes", minutes).printf (minutes);
        }

        // 2 hours, 30 minutes etc
        ulong hours = (ulong) Math.floor ((double) time_span / (double) TimeSpan.HOUR);

        time_span -= hours * TimeSpan.HOUR;

        ulong minutes = (ulong) Math.round ((double) time_span / (double) TimeSpan.MINUTE);

        if (minutes > 0) {
            // Translators: time interval, %lu represents the number of minutes
            var minutes_str = ngettext ("%lu minute", "%lu minutes", minutes).printf (minutes);

            // Translators: time interval, %lu represents the number of hours
            return ngettext ("%lu hour, %s", "%lu hours, %s", hours).printf (hours, minutes_str);
        }

        // Translators: time interval, %lu represents the number of hours
        return ngettext ("%lu hour", "%lu hours", hours).printf (hours);
    }
}
