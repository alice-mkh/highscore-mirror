// This file is part of Highscore. License: GPL-3.0+.

using GL;

public struct Highscore.VideoFilterAttribution {
    string shader_name;
    string[] authors;
    string[] copyright;
    Gtk.License license;
    string? license_text;
    string origin;
}

public enum Highscore.VideoFilter {
    NEAREST,
    AANN,
    BICUBIC,
    XBRZ;

    public static VideoFilter[] all () {
        return { NEAREST, AANN, BICUBIC, XBRZ, };
    }

    public string to_string () {
        switch (this) {
            case NEAREST:
                return "nearest";
            case AANN:
                return "aann";
            case BICUBIC:
                return "bicubic";
            case XBRZ:
                return "xbrz";
            default:
                assert_not_reached ();
        }
    }

    public static VideoFilter? from_string (string str) {
        if (str == "nearest")
            return NEAREST;
        if (str == "aann")
            return AANN;
        if (str == "bicubic")
            return BICUBIC;
        if (str == "xbrz")
            return XBRZ;

        return null;
    }

    public string get_name () {
        switch (this) {
            case NEAREST:
                return _("Nearest");
            case AANN:
                return _("Anti-Aliased");
            case BICUBIC:
                return _("Bicubic");
            case XBRZ:
                return _("Smooth");
            default:
                assert_not_reached ();
        }
    }

    public string get_shader_path () {
        string dir = "/app/drey/Highscore/display/glsl/filters";
        string name = to_string ();

        return @"$dir/$name.glsl";
    }

    public GLFilterMode get_texture_min_filter () {
        switch (this) {
            case NEAREST:
                return GLFilterMode.NEAREST;
            case AANN:
                return GLFilterMode.NEAREST;
            case BICUBIC:
                return GLFilterMode.LINEAR;
            case XBRZ:
                return GLFilterMode.NEAREST;
            default:
                assert_not_reached ();
        }
    }

    public GLFilterMode get_texture_mag_filter () {
        switch (this) {
            case NEAREST:
                return GLFilterMode.NEAREST;
            case AANN:
                return GLFilterMode.NEAREST;
            case BICUBIC:
                return GLFilterMode.LINEAR;
            case XBRZ:
                return GLFilterMode.NEAREST;
            default:
                assert_not_reached ();
        }
    }

    public GLWrapMode get_texture_wrap () {
        switch (this) {
            case NEAREST:
                return BORDER;
            case AANN:
                return EDGE;
            case BICUBIC:
                return EDGE;
            case XBRZ:
                return EDGE;
            default:
                assert_not_reached ();
        }
    }

    public VideoFilterAttribution? get_attribution () {
        switch (this) {
            case NEAREST:
                return null;
            case AANN:
                return {
                    "AANN Shader",
                    { "nyanpasu6", "wareya" },
                    null,
                    MIT_X11,
                    null,
                    "https://github.com/hizzlekizzle/quark-shaders/tree/master/AANN.shader",
                };
            case BICUBIC:
                return {
                    "Bicubic Shader",
                    { "Team XBMC", "Stefanos A." },
                    { "Copyright (C) 2010 Team XBMC", "Copyright (C) 2011 Stefanos A." },
                    GPL_2_0,
                    null,
                    "https://github.com/libretro/glsl-shaders/blob/master/cubic/shaders/bicubic.glsl",
                };
            case XBRZ:
                return {
                    "xBRZ-Freescale Shader",
                    { "Hyllian", "Zenju" },
                    null,
                    CUSTOM,
                    "Hyllian's xBR-vertex code and texel mapping" +
                    "\n\n" +
                    "Copyright (C) 2011/2016 Hyllian - sergiogdb@gmail.com" +
                    "\n\n" +
                    "Permission is hereby granted, free of charge, to any person obtaining a copy " +
                    "of this software and associated documentation files (the \"Software\"), to deal " +
                    "in the Software without restriction, including without limitation the rights " +
                    "to use, copy, modify, merge, publish, distribute, sublicense, and/or sell " +
                    "copies of the Software, and to permit persons to whom the Software is " +
                    "furnished to do so, subject to the following conditions:" +
                    "\n\n" +
                    "The above copyright notice and this permission notice shall be included in " +
                    "all copies or substantial portions of the Software." +
                    "\n\n" +
                    "THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR " +
                    "IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, " +
                    "FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE " +
                    "AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER " +
                    "LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, " +
                    "OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN " +
                    "THE SOFTWARE." +
                    "\n\n" +
                    "This shader also uses code and/or concepts from xBRZ as it appears " +
                    "in the Desmume source code. The license for which is as follows:" +
                    "\n\n" +
                    "This file is part of the HqMAME project. It is distributed under " +
                    "GNU General Public License: http://www.gnu.org/licenses/gpl-3.0" +
                    "\n" +
                    "Copyright (C) Zenju (zenju AT gmx DOT de) - All Rights Reserved",
                    "https://github.com/libretro/glsl-shaders/blob/master/xbrz/shaders/xbrz-freescale.glsl",
                };
            default:
                assert_not_reached ();
        }

    }

    public static void bind_settings (
        Settings settings,
        string key,
        Object obj,
        string prop,
        SettingsBindFlags flags
    ) {
        settings.bind_with_mapping (
            key, obj, prop, flags,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = from_string (str);

                if (mode == null) {
                    critical ("Unknown video filter: %s", str);
                    value = AANN;
                } else {
                    value = (VideoFilter) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (VideoFilter) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );
    }
}
