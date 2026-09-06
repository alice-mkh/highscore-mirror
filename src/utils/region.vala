// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.Region {
    ASIA,
    NORTH_AMERICA,
    EUROPE,
    FRANCE,
    BRAZIL;

    public bool is_pal () {
        return this == EUROPE || this == FRANCE;
    }

    public static Region[] all () {
        return {
            ASIA, NORTH_AMERICA, EUROPE, FRANCE, BRAZIL
        };
    }

    public string to_string () {
        switch (this) {
            case ASIA:
                return "asia";
            case NORTH_AMERICA:
                return "north-america";
            case EUROPE:
                return "europe";
            case FRANCE:
                return "france";
            case BRAZIL:
                return "brazil";
            default:
                assert_not_reached ();
        }
    }

    public static Region? from_string (string str) {
        if (str == "asia")
            return ASIA;

        if (str == "north-america")
            return NORTH_AMERICA;

        if (str == "europe")
            return EUROPE;

        if (str == "france")
            return FRANCE;

        if (str == "brazil")
            return BRAZIL;

        return null;
    }

    public string get_display_name () {
        switch (this) {
            case ASIA:
                return _("Asia");
            case NORTH_AMERICA:
                return _("North America");
            case EUROPE:
                return _("Europe");
            case FRANCE:
                return _("France");
            case BRAZIL:
                return _("Brazil");
            default:
                assert_not_reached ();
        }
    }
}

namespace Highscore.RegionUtils {
    private Region? current;

    internal Region? determine_current () {
        var settings = new Settings ("app.drey.Highscore");
        var region_str = settings.get_string ("region");

        if (region_str == "auto")
            return get_auto ();

        var region = Region.from_string (region_str);

        if (unlikely (region == null))
            warning ("Unknown region: %s", region_str);

        return region;
    }

    internal Region get_auto () {
        /* Translators: this string determines which region will the Auto
           setting use. Regions determine platform names, for example,
           whether it's Mega Drive or Sega Genesis.
           The available regions are: "region:asia", "region:north-america",
           "region:europe", "region:france", "region:brazil". Any other
           values are unsupported. If none of the regions fit, open an
           issue. */
        var auto_region_str = _("region:north-america");

        if (auto_region_str.has_prefix ("region:")) {
            var region = Region.from_string (auto_region_str.offset (7));

            if (region != null)
                return region;
        }

        warning ("Whoever translated \"region:north-america\" did so wrongly.");

        return NORTH_AMERICA;
    }

    internal Region get_current () {
        if (unlikely (current == null)) {
            current = determine_current ();

            if (current == null)
                current = NORTH_AMERICA;
        }

        return current;
    }
}
