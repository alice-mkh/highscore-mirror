// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Debug {
    [Flags]
    public enum Flags {
        BACKTRACE,
        VALGRIND,
        WELCOME,
        NO_DMABUF,
        INTERNAL_FILTERS,
        NO_USER_FILTERS,
        PARSERS,
        PERFORMANCE,
        PERFORMANCE_PROMPTS,
        NO_CORES;

        public string get_name () {
            switch (this) {
                case BACKTRACE:
                    return "backtrace";
                case VALGRIND:
                    return "valgrind";
                case WELCOME:
                    return "welcome";
                case NO_DMABUF:
                    return "no-dmabuf";
                case INTERNAL_FILTERS:
                    return "internal-filters";
                case NO_USER_FILTERS:
                    return "no-user-filters";
                case PARSERS:
                    return "parsers";
                case PERFORMANCE:
                    return "performance";
                case PERFORMANCE_PROMPTS:
                    return "performance-prompts";
                case NO_CORES:
                    return "no-cores";
                default:
                    assert_not_reached ();
            }
        }

        public string get_description () {
            switch (this) {
                case BACKTRACE:
                    return "Print backtrace when subprocess crashes";
                case VALGRIND:
                    return "Run subprocess in Valgrind";
                case WELCOME:
                    return "Always show the welcome dialog";
                case NO_DMABUF:
                    return "Disable dmabuf rendering";
                case INTERNAL_FILTERS:
                    return "Show internal video filters in preferences";
                case NO_USER_FILTERS:
                    return "Hide user video filters in preferences";
                case PARSERS:
                    return "Print information about game parsing";
                case PERFORMANCE:
                    return "Print information about game performance";
                case PERFORMANCE_PROMPTS:
                    return "Always show prompts for performance preferences";
                case NO_CORES:
                    return "Ignore installed cores";
                default:
                    assert_not_reached ();
            }
        }

        public static Flags? parse_name (string name) {
            if (name == "backtrace")
                return BACKTRACE;
            if (name == "valgrind")
                return VALGRIND;
            if (name == "welcome")
                return WELCOME;
            if (name == "no-dmabuf")
                return NO_DMABUF;
            if (name == "internal-filters")
                return INTERNAL_FILTERS;
            if (name == "no-user-filters")
                return NO_USER_FILTERS;
            if (name == "parsers")
                return PARSERS;
            if (name == "performance")
                return PERFORMANCE;
            if (name == "performance-prompts")
                return PERFORMANCE_PROMPTS;
            if (name == "no-cores")
                return NO_CORES;

            return null;
        }

        public static Flags[] all () {
            return {
                BACKTRACE, VALGRIND, WELCOME, NO_DMABUF, INTERNAL_FILTERS,
                NO_USER_FILTERS, PARSERS, PERFORMANCE, PERFORMANCE_PROMPTS,
                NO_CORES,
            };
        }
    }

    private static Flags flags;

    public static Flags get_flags () {
        return flags;
    }

    public void parse (bool silent) {
        var value = Environment.get_variable ("HIGHSCORE_DEBUG");
        bool help = false;

        flags = 0;

        if (value == null)
            return;

        var names = value.split (":");

        foreach (var name in names) {
            if (name == "help") {
                help = true;
                continue;
            }

            var flag = Flags.parse_name (name);

            if (flag != null)
                flags |= flag;
            else if (!silent)
                print ("Unknown value: \"%s\". Try HIGHSCORE_DEBUG=help\n", name);
        }

        if (!silent && help) {
            print ("Supported HIGHSCORE_DEBUG values:\n");

            foreach (var flag in Flags.all ())
                print ("  %-20s %s\n", flag.get_name (), flag.get_description ());

            print ("\n");
            print ("Multiple values can be given, separated by :.\n");
        }
    }
}
