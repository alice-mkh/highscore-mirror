// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.VideoFilterError {
    INVALID_FILTER,
    DUPLICATE_PASS_NAME,
    DUPLICATE_TEXTURE,
    DUPLICATE_SETTING,
    MISSING_NAME,
    MISSING_PATH,
    INVALID_CATEGORY,
    INVALID_HISTORY,
    INVALID_PASSES,
    INVALID_DIMENSION,
    INVALID_VECTOR,
    INVALID_FILTER_MODE,
    INVALID_OVERSCAN_MODE,
    INVALID_DEINTERLACING,
    INVALID_WRAP_MODE,
    INVALID_FORMAT,
    INVALID_MODULO,
    INVALID_FILE,
    INVALID_UNIFORM,
    INVALID_SETTING,
    COMPILE_FAILURE,
}

public class Highscore.VideoFilterDescription : Object {
    private static Regex? dimension_regex = null;
    private static Regex? dimension_px_regex = null;
    private static Regex? vec2_regex = null;
    private static Regex? vec3_regex = null;
    private static Regex? vec4_regex = null;
    private const string FLOAT_REGEX = "(-?[0-9]+\\.[0-9]+)";

    private const VideoFilterCategory DEFAULT_CATEGORIES = ALL;
    private const VideoFilterDimensionType DEFAULT_DIMENSION = FILL;
    private const GLFilterMode DEFAULT_FILTER = LINEAR;
    private const GLWrapMode DEFAULT_WRAP = BORDER;
    private const GLInternalTextureFormat DEFAULT_FORMAT = RGBA8;
    private const VideoFilterOverscanMode DEFAULT_OVERSCAN = CLAMP;
    private const int DEFAULT_MODULO = 300;

    public string name { get; private set; }
    public string display_name { get; private set; }
    public bool is_internal { get; private set; }
    public string? internal_name { get; private set; }
    public VideoFilterCategory categories { get; private set; }
    public string[]? authors { get; private set; }
    public string[]? copyright { get; private set; }
    public Gtk.License license { get; private set; }
    public string? license_text { get; private set; }
    public string[]? sources { get; private set; }
    public int history_frames { get; private set; }
    public VideoFilterOverscanMode overscan_mode { get; private set; }
    public bool custom_deinterlacing { get; private set; }
    public int deinterlace_frames { get; private set; }
    public bool color_correction { get; private set; }
    public bool grayscale { get; private set; }
    public bool handle_blur { get; private set; }

    private Pass[] passes;
    private Texture[] textures;
    private HashTable<string, VideoFilterSetting> uniform_to_setting;
    private VideoFilterSetting[] settings;
    private File dir;
    private VideoFilterUniform[]? uniforms;
    private VideoFilterMacro[]? macros;

    public class Pass {
        public string? name;
        public VideoFilterDimensionType width_type;
        public float width;
        public int min_width;
        public int max_width;
        public VideoFilterDimensionType height_type;
        public float height;
        public int min_height;
        public int max_height;
        public GLFilterMode filter_mode;
        public GLWrapMode wrap_mode;
        public GLInternalTextureFormat format;
        public int modulo;
        public string? vertex;
        public string? fragment;
        public VideoFilterUniform[]? uniforms;
        public VideoFilterMacro[]? macros;
        public bool deinterlacing;
    }

    public class Texture {
        public string name;
        public string path;
        public GLFilterMode filter_mode;
        public GLWrapMode wrap_mode;
    }

    public VideoFilterDescription (File file, string name) throws VideoFilterError {
        this.name = name;

        dir = file.get_parent ();

        try {
            var path = file.get_path ();
            var keyfile = new KeyFile ();
            keyfile.load_from_file (path, KeyFileFlags.NONE);

            if (likely (keyfile.has_key ("Metadata", "Name")))
                display_name = keyfile.get_locale_string ("Metadata", "Name");
            else
                throw new VideoFilterError.MISSING_NAME ("Filter must have a name");

            if (keyfile.has_key ("Metadata", "Internal"))
                is_internal = keyfile.get_boolean ("Metadata", "Internal");
            else
                is_internal = false;

            if (keyfile.has_key ("Metadata", "InternalName"))
                internal_name = keyfile.get_locale_string ("Metadata", "InternalName");
            else
                internal_name = null;

            if (keyfile.has_key ("Metadata", "Categories")) {
                var categories_list = keyfile.get_string_list ("Metadata", "Categories");

                categories = 0;

                foreach (var category_str in categories_list) {
                    var c2 = VideoFilterCategory.from_string (category_str);
                    if (c2 == null) {
                        throw new VideoFilterError.INVALID_CATEGORY (
                            "Unknown category: %s", category_str
                        );
                    }

                    categories = categories | c2;
                }
            } else {
                categories = DEFAULT_CATEGORIES;
            }

            if (keyfile.has_key ("Metadata", "Authors"))
                authors = keyfile.get_string_list ("Metadata", "Authors");
            else
                authors = null;

            if (keyfile.has_key ("Metadata", "Copyright"))
                copyright = keyfile.get_string_list ("Metadata", "Copyright");
            else
                copyright = null;

            string? license_type_str;
            if (keyfile.has_key ("Metadata", "License"))
                license_type_str = keyfile.get_string ("Metadata", "License");
            else
                license_type_str = null;

            if (keyfile.has_key ("Metadata", "LicensePath")) {
                var license_path = keyfile.get_string ("Metadata", "LicensePath");

                try {
                    license_text = read_file (license_path).strip ();
                } catch (Error e) {
                    throw new VideoFilterError.INVALID_FILE (
                        "Failed to read license: %s", e.message
                    );
                }
            } else {
                license_text = null;
            }

            if (license_type_str != null)
                license = LicenseUtils.spdx_to_license (license_type_str);
            else if (license_text != null)
                license = CUSTOM;
            else
                license = UNKNOWN;

            if (keyfile.has_key ("Metadata", "Sources"))
                sources = keyfile.get_string_list ("Metadata", "Sources");
            else
                sources = null;

            int n_passes = 1;

            if (keyfile.has_key ("Metadata", "Passes")) {
                n_passes = keyfile.get_integer ("Metadata", "Passes");

                if (unlikely (n_passes < 1)) {
                    throw new VideoFilterError.INVALID_PASSES (
                        "Filter must have 1 or more passes, specified %d", n_passes
                    );
                }
            }

            if (keyfile.has_key ("Metadata", "HistoryFrames")) {
                history_frames = keyfile.get_integer ("Metadata", "HistoryFrames");

                if (unlikely (history_frames < 0)) {
                    throw new VideoFilterError.INVALID_HISTORY (
                        "Filter cannot have a negative number of history " +
                        "frames, specified %d", n_passes
                    );
                }
            } else {
                history_frames = 0;
            }

            if (keyfile.has_key ("Metadata", "Overscan")) {
                var overscan_str = keyfile.get_string ("Metadata", "Overscan");
                var mode = VideoFilterOverscanMode.from_string (overscan_str);

                if (unlikely (mode == null)) {
                    throw new VideoFilterError.INVALID_OVERSCAN_MODE (
                        "Invalid overscan mode: %s", overscan_str
                    );
                } else {
                    overscan_mode = mode;
                }
            } else {
                overscan_mode = DEFAULT_OVERSCAN;
            }

            string? deinterlace_after = null;

            if (keyfile.has_key ("Metadata", "DeinterlaceAfter")) {
                deinterlace_after = keyfile.get_string ("Metadata", "DeinterlaceAfter");

                if (deinterlace_after == "none")
                    deinterlace_after = null;
            } else {
                deinterlace_after = null;
            }

            string? deinterlace_pass = null;

            if (keyfile.has_key ("Metadata", "DeinterlacePass"))
                deinterlace_pass = keyfile.get_string ("Metadata", "DeinterlacePass");
            else
                deinterlace_pass = null;

            if (keyfile.has_key ("Metadata", "DeinterlaceFrames"))
                deinterlace_frames = keyfile.get_integer ("Metadata", "DeinterlaceFrames");
            else
                deinterlace_frames = 1;

            if (keyfile.has_key ("Metadata", "ColorCorrection"))
                color_correction = keyfile.get_boolean ("Metadata", "ColorCorrection");
            else
                color_correction = true;

            if (keyfile.has_key ("Metadata", "Grayscale"))
                grayscale = keyfile.get_boolean ("Metadata", "Grayscale");
            else
                grayscale = true;

            if (keyfile.has_key ("Metadata", "HandleBlur"))
                handle_blur = keyfile.get_boolean ("Metadata", "HandleBlur");
            else
                handle_blur = false;

            uniforms = try_parse_uniforms (keyfile, "Metadata", -1);
            macros = try_parse_macros (keyfile, "Metadata");

            passes = {};
            var pass_names = new GenericSet<string> (str_hash, str_equal);

            if (deinterlace_pass == null && deinterlace_after == null)
                insert_deinterlacing_pass ();

            if (deinterlace_pass != null) {
                if (unlikely (deinterlace_frames < 1)) {
                    throw new VideoFilterError.INVALID_DEINTERLACING (
                        "DeinterlaceFrames must be 1 or more"
                    );
                }
            } else {
                deinterlace_frames = 0;
            }

            for (int i = 0; i < n_passes; i++) {
                var pass = try_parse_pass (keyfile, i);

                if (unlikely ((pass.min_width >= 0 || pass.max_width >= 0) && pass.width_type != PERCENTAGE)) {
                    throw new VideoFilterError.INVALID_DIMENSION (
                        "MinWidth and MaxWidth can only be used with percentage widths"
                    );
                }

                if (unlikely ((pass.min_height >= 0 || pass.max_height >= 0) && pass.height_type != PERCENTAGE)) {
                    throw new VideoFilterError.INVALID_DIMENSION (
                        "MinHeight and MaxHeight can only be used with percentage heights"
                    );
                }

                if (unlikely (pass.min_width >= 0 && pass.max_width >= 0 && pass.min_width > pass.max_width)) {
                    throw new VideoFilterError.INVALID_DIMENSION (
                        "MinWidth cannot be smaller than MaxWidth"
                    );
                }

                if (unlikely (pass.min_height >= 0 && pass.max_height >= 0 && pass.min_height > pass.max_height)) {
                    throw new VideoFilterError.INVALID_DIMENSION (
                        "MinHeight cannot be smaller than MaxHeight"
                    );
                }

                if (pass.name != null) {
                    if (unlikely (pass.name in pass_names)) {
                        throw new VideoFilterError.DUPLICATE_PASS_NAME (
                            "Duplicate pass name: %s", pass.name
                        );
                    }

                    pass_names.add (pass.name);

                    if (deinterlace_pass == pass.name)
                        pass.deinterlacing = true;
                }

                passes += pass;

                if (deinterlace_after != null && pass.name == deinterlace_after)
                    insert_deinterlacing_pass ();
            }

            custom_deinterlacing = (deinterlace_pass != null);

            var groups = keyfile.get_groups ();
            var texture_names = new GenericSet<string> (str_hash, str_equal);

            settings = {};
            uniform_to_setting = new HashTable<string, VideoFilterSetting> (str_hash, str_equal);

            foreach (var group in groups) {
                if (group.has_prefix ("Texture ")) {
                    var texture_name = group.substring (8).strip ();

                    if (unlikely (texture_name in texture_names)) {
                        throw new VideoFilterError.DUPLICATE_TEXTURE (
                            "Duplicate texture: %s", texture_name
                        );
                    }

                    texture_names.add (texture_name);
                    textures += try_parse_texture (keyfile, texture_name);
                }

                if (group.has_prefix ("Setting ")) {
                    var uniform = group.substring (7).strip ();

                    if (unlikely (uniform in uniform_to_setting)) {
                        throw new VideoFilterError.DUPLICATE_SETTING (
                            "Duplicate setting: %s", uniform
                        );
                    }

                    var setting = try_parse_setting (keyfile, uniform);

                    settings += setting;
                    uniform_to_setting[uniform] = setting;
                }
            }

            if (unlikely (deinterlace_after != null && deinterlace_pass != null)) {
                throw new VideoFilterError.INVALID_DEINTERLACING (
                    "Both DeinterlaceAfter and DeinterlacePass are specified"
                );
            }

            if (unlikely (deinterlace_pass == null && deinterlace_frames != 0)) {
                throw new VideoFilterError.INVALID_DEINTERLACING (
                    "DeinterlaceFrames is specified while DeinterlacePass isn't"
                );
            }

            if (deinterlace_pass != null) {
                if (unlikely (!(deinterlace_pass in pass_names))) {
                    throw new VideoFilterError.INVALID_DEINTERLACING (
                        "DeinterlacePass pass doesn't exist: %s", deinterlace_pass
                    );
                }
            }

            if (deinterlace_after != null) {
                if (unlikely (!(deinterlace_after in pass_names))) {
                    throw new VideoFilterError.INVALID_DEINTERLACING (
                        "DeinterlaceAfter pass doesn't exist: %s", deinterlace_after
                    );
                }

                foreach (var pass in passes) {
                    if (pass.deinterlacing)
                        break;

                    if (unlikely (pass.height_type != PERCENTAGE || pass.height != 1.0)) {
                        throw new VideoFilterError.INVALID_DEINTERLACING (
                            "All passes before the DeinterlaceAfter pass must have height set to 100%"
                        );
                    }
                }
            }
        } catch (KeyFileError e) {
            throw new VideoFilterError.INVALID_FILTER ("Invalid filter: %s", e.message);
        } catch (FileError e) {
            throw new VideoFilterError.INVALID_FILTER ("Invalid filter: %s", e.message);
        }
    }

    private void insert_deinterlacing_pass () {
        var data = new Pass ();

        data.deinterlacing = true;
        data.name = null;
        data.width_type = PERCENTAGE;
        data.width = 1;
        data.min_width = -1;
        data.max_width = -1;
        data.height_type = DEINTERLACING;
        data.height = 1;
        data.min_height = -1;
        data.max_height = -1;
        data.filter_mode = NEAREST;
        data.wrap_mode = DEFAULT_WRAP;
        data.format = DEFAULT_FORMAT;
        data.modulo = DEFAULT_MODULO;
        data.vertex = null;
        data.fragment = null;
        data.uniforms = null;

        passes += data;
    }

    private Pass try_parse_pass (KeyFile keyfile, int i) throws KeyFileError, VideoFilterError {
        var group_name = @"Pass $(i + 1)";
        var ret = new Pass ();

        ret.deinterlacing = false;

        if (keyfile.has_key (group_name, "Name"))
            ret.name = keyfile.get_string (group_name, "Name").strip ();
        else
            ret.name = null;

        if (keyfile.has_key (group_name, "Width")) {
            string width_str = keyfile.get_string (group_name, "Width");
            ret.width = parse_dimension (width_str, out ret.width_type);
        } else {
            ret.width = 0;
            ret.width_type = FILL;
        }

        if (keyfile.has_key (group_name, "MinWidth")) {
            string min_width_str = keyfile.get_string (group_name, "MinWidth");

            if (min_width_str == "none")
                ret.min_width = -1;
            else
                ret.min_width = parse_dimension_px (min_width_str);
        } else {
            ret.min_width = -1;
        }

        if (keyfile.has_key (group_name, "MaxWidth")) {
            string max_width_str = keyfile.get_string (group_name, "MaxWidth");

            if (max_width_str == "none")
                ret.max_width = -1;
            else
                ret.max_width = parse_dimension_px (max_width_str);
        } else {
            ret.max_width = -1;
        }

        if (keyfile.has_key (group_name, "Height")) {
            string height_str = keyfile.get_string (group_name, "Height");
            ret.height = parse_dimension (height_str, out ret.height_type);
        } else {
            ret.height = -1;
            ret.height_type = FILL;
        }

        if (keyfile.has_key (group_name, "MinHeight")) {
            string min_height_str = keyfile.get_string (group_name, "MinHeight");

            if (min_height_str == "none")
                ret.min_height = -1;
            else
                ret.min_height = parse_dimension_px (min_height_str);
        } else {
            ret.min_height = -1;
        }

        if (keyfile.has_key (group_name, "MaxHeight")) {
            string max_height_str = keyfile.get_string (group_name, "MaxHeight");

            if (max_height_str == "none")
                ret.max_height = -1;
            else
                ret.max_height = parse_dimension_px (max_height_str);
        } else {
            ret.max_height = -1;
        }

        if (keyfile.has_key (group_name, "Filter")) {
            string filter_str = keyfile.get_string (group_name, "Filter");
            var filter_mode = GLFilterMode.from_string (filter_str);

            if (unlikely (filter_mode == null)) {
                throw new VideoFilterError.INVALID_FILTER_MODE (
                    "Invalid filter mode: %s", filter_str
                );
            } else {
                ret.filter_mode = filter_mode;
            }
        } else {
            ret.filter_mode = DEFAULT_FILTER;
        }

        if (keyfile.has_key (group_name, "Wrap")) {
            string wrap_str = keyfile.get_string (group_name, "Wrap");
            var wrap_mode = GLWrapMode.from_string (wrap_str);

            if (unlikely (wrap_mode == null)) {
                throw new VideoFilterError.INVALID_WRAP_MODE (
                    "Invalid wrap mode: %s", wrap_str
                );
            } else {
                ret.wrap_mode = wrap_mode;
            }
        } else {
            ret.wrap_mode = DEFAULT_WRAP;
        }

        if (keyfile.has_key (group_name, "Format")) {
            string format_str = keyfile.get_string (group_name, "Format");
            var format = GLInternalTextureFormat.from_string (format_str);

            if (unlikely (format == null)) {
                throw new VideoFilterError.INVALID_FORMAT (
                    "Invalid format: %s", format_str
                );
            } else {
                ret.format = format;
            }
        } else {
            ret.format = DEFAULT_FORMAT;
        }

        if (keyfile.has_key (group_name, "Modulo")) {
            ret.modulo = keyfile.get_integer (group_name, "Modulo");

            if (unlikely (ret.modulo < 1)) {
                throw new VideoFilterError.INVALID_MODULO (
                    "Modulo must be greater than 0, specified %d", ret.modulo
                );
            }
        } else {
            ret.modulo = DEFAULT_MODULO;
        }

        if (keyfile.has_key (group_name, "Vertex")) {
            ret.vertex = keyfile.get_string (group_name, "Vertex");

            ensure_file (ret.vertex);
        } else {
            ret.vertex = null;
        }

        if (keyfile.has_key (group_name, "Fragment")) {
            ret.fragment = keyfile.get_string (group_name, "Fragment");

            ensure_file (ret.fragment);
        } else {
            ret.fragment = null;
        }

        ret.uniforms = try_parse_uniforms (keyfile, group_name, i);
        ret.macros = try_parse_macros (keyfile, group_name);

        return ret;
    }

    private VideoFilterUniform[]? try_parse_uniforms (
        KeyFile keyfile,
        string group_name,
        int pass
    ) throws KeyFileError, VideoFilterError {
        var keys = keyfile.get_keys (group_name);
        VideoFilterUniform[] ret = {};

        foreach (var key in keys) {
            if (!key.has_prefix ("Uniform "))
                continue;

            var param_name = key.substring (8).strip ();
            var str_value = keyfile.get_string (group_name, key).strip ();

            if (str_value == "true") {
                ret += new VideoFilterUniform.bool (param_name, true);
                continue;
            }

            if (str_value == "false") {
                ret += new VideoFilterUniform.bool (param_name, false);
                continue;
            }

            try {
                int value = keyfile.get_integer (group_name, key);

                ret += new VideoFilterUniform.int (param_name, value);
                continue;
            } catch (Error e) {
                // Do nothing, we should try it as double as well
            }

            try {
                float value = (float) keyfile.get_double (group_name, key);

                ret += new VideoFilterUniform.float (param_name, value);
                continue;
            } catch (Error e) {
            }

            if (str_value.has_prefix ("vec2")) {
                var vec = parse_vec2 (str_value);

                ret += new VideoFilterUniform.vec2 (param_name, vec);
                continue;
            }

            if (str_value.has_prefix ("vec3")) {
                var vec = parse_vec3 (str_value);

                ret += new VideoFilterUniform.vec3 (param_name, vec);
                continue;
            }

            if (str_value.has_prefix ("vec4")) {
                var vec = parse_vec4 (str_value);

                ret += new VideoFilterUniform.vec4 (param_name, vec);
                continue;
            }

            if (pass < 0) {
                throw new VideoFilterError.INVALID_UNIFORM (
                    "Global uniform %s has invalid value: %s",
                    param_name, str_value
                );
            } else {
                throw new VideoFilterError.INVALID_UNIFORM (
                    "Uniform %s for pass %d has invalid value: %s",
                    param_name, pass + 1, str_value
                );
            }
        }

        if (ret.length == 0)
            return null;

        return ret;
    }

    private VideoFilterMacro[]? try_parse_macros (
        KeyFile keyfile,
        string group_name
    ) throws KeyFileError, VideoFilterError {
        var keys = keyfile.get_keys (group_name);
        VideoFilterMacro[] ret = {};

        foreach (var key in keys) {
            if (!key.has_prefix ("Define "))
                continue;

            var param_name = key.substring (7).strip ();
            var str_value = keyfile.get_string (group_name, key).strip ();

            ret += new VideoFilterMacro (param_name, str_value);
        }

        if (ret.length == 0)
            return null;

        return ret;
    }

    private Texture try_parse_texture (KeyFile keyfile, string name) throws KeyFileError, VideoFilterError {
        var group_name = @"Texture $(name)";
        var ret = new Texture ();

        ret.name = name;

        if (likely (keyfile.has_key (group_name, "Path"))) {
            ret.path = keyfile.get_string (group_name, "Path");

            ensure_file (ret.path);
        } else {
            throw new VideoFilterError.MISSING_PATH ("Texture %s must have a path", name);
        }

        if (keyfile.has_key (group_name, "Filter")) {
            string filter_str = keyfile.get_string (group_name, "Filter");
            var filter_mode = GLFilterMode.from_string (filter_str);

            if (unlikely (filter_mode == null)) {
                throw new VideoFilterError.INVALID_FILTER_MODE (
                    "Invalid filter mode: %s", filter_str
                );
            } else {
                ret.filter_mode = filter_mode;
            }
        } else {
            ret.filter_mode = DEFAULT_FILTER;
        }

        if (keyfile.has_key (group_name, "Wrap")) {
            string wrap_str = keyfile.get_string (group_name, "Wrap");
            var wrap_mode = GLWrapMode.from_string (wrap_str);

            if (unlikely (wrap_mode == null)) {
                throw new VideoFilterError.INVALID_WRAP_MODE (
                    "Invalid wrap mode: %s", wrap_str
                );
            } else {
                ret.wrap_mode = wrap_mode;
            }
        } else {
            ret.wrap_mode = DEFAULT_WRAP;
        }

        return ret;
    }

    private struct SharedSettingData {
        string name;
        string description;
        VideoFilterSetting.SettingType type;
        bool starts_section;
        string? section_title;
    }

    private VideoFilterSetting try_parse_setting (
        KeyFile keyfile,
        string uniform
    ) throws KeyFileError, VideoFilterError {
        var group_name = @"Setting $(uniform)";

        SharedSettingData data = {};

        if (likely (keyfile.has_key (group_name, "Name"))) {
            data.name = keyfile.get_locale_string (group_name, "Name");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Name not specified for setting %s", uniform
            );
        }

        if (keyfile.has_key (group_name, "Description"))
            data.description = keyfile.get_locale_string (group_name, "Description");
        else
            data.description = "";

        if (keyfile.has_key (group_name, "StartsSection"))
            data.starts_section = keyfile.get_boolean (group_name, "StartsSection");
        else
            data.starts_section = false;

        if (keyfile.has_key (group_name, "SectionTitle"))
            data.section_title = keyfile.get_locale_string (group_name, "SectionTitle");
        else
            data.section_title = null;

        if (likely (keyfile.has_key (group_name, "Type"))) {
            string type_str = keyfile.get_string (group_name, "Type");
            var setting_type = VideoFilterSetting.SettingType.from_string (type_str);
            if (unlikely (setting_type == null)) {
                throw new VideoFilterError.INVALID_SETTING (
                    "Setting %s has invalid type %s", uniform, type_str
                );
            }
            data.type = setting_type;
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing setting type for setting %s", uniform
            );
        }

        switch (data.type) {
            case BOOL:
                return try_parse_bool_setting (keyfile, uniform, data);
            case INT:
                return try_parse_int_setting (keyfile, uniform, data);
            case FLOAT:
                return try_parse_float_setting (keyfile, uniform, data);
            case ENUM:
                return try_parse_enum_setting (keyfile, uniform, data);
            default:
                assert_not_reached ();
        }
    }

    private VideoFilterSetting try_parse_bool_setting (
        KeyFile keyfile,
        string uniform,
        SharedSettingData data
    ) throws KeyFileError, VideoFilterError {
        var group_name = @"Setting $(uniform)";
        bool default_value;

        if (likely (keyfile.has_key (group_name, "Default"))) {
            default_value = keyfile.get_boolean (group_name, "Default");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing default value for setting %s", uniform
            );
        }

        return new VideoFilterSettingBool (
            uniform, data.name, data.description,
            data.starts_section, data.section_title,
            default_value
        );
    }

    private VideoFilterSetting try_parse_int_setting (
        KeyFile keyfile,
        string uniform,
        SharedSettingData data
    ) throws KeyFileError, VideoFilterError {
        var group_name = @"Setting $(uniform)";
        int default_value, minimum, maximum, step;
        VideoFilterSettingNumeric.Presentation presentation;

        if (keyfile.has_key (group_name, "Presentation")) {
            var presentation_str = keyfile.get_string (group_name, "Presentation");
            var pr = VideoFilterSettingNumeric.Presentation.from_string (presentation_str);

            if (unlikely (pr == null)) {
                throw new VideoFilterError.INVALID_SETTING (
                    "Invalid presentation %s for setting %s",
                    presentation_str, uniform
                );
            }

            presentation = pr;
        } else {
            presentation = SLIDER;
        }

        if (likely (keyfile.has_key (group_name, "Default"))) {
            default_value = keyfile.get_integer (group_name, "Default");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing default value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Minimum"))) {
            minimum = keyfile.get_integer (group_name, "Minimum");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing minimum value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Maximum"))) {
            maximum = keyfile.get_integer (group_name, "Maximum");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing maximum value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Step"))) {
            step = keyfile.get_integer (group_name, "Step");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing step value for setting %s", uniform
            );
        }

        if (unlikely (minimum > maximum)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Minimum cannot be larger than maximum for setting %s", uniform
            );
        }

        if (unlikely (default_value < minimum)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Default cannot be smaller than minimum for setting %s", uniform
            );
        }

        if (unlikely (default_value > maximum)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Default cannot be larger than maximum for setting %s", uniform
            );
        }

        return new VideoFilterSettingInt (
            uniform, data.name, data.description,
            data.starts_section, data.section_title,
            presentation, default_value, minimum, maximum, step
        );
    }

    private VideoFilterSetting try_parse_float_setting (
        KeyFile keyfile,
        string uniform,
        SharedSettingData data
    ) throws KeyFileError, VideoFilterError {
        var group_name = @"Setting $(uniform)";
        float default_value, minimum, maximum, step;
        VideoFilterSettingNumeric.Presentation presentation;

        if (keyfile.has_key (group_name, "Presentation")) {
            var presentation_str = keyfile.get_string (group_name, "Presentation");
            var pr = VideoFilterSettingNumeric.Presentation.from_string (presentation_str);

            if (unlikely (pr == null)) {
                throw new VideoFilterError.INVALID_SETTING (
                    "Invalid presentation %s for setting %s",
                    presentation_str, uniform
                );
            }

            presentation = pr;
        } else {
            presentation = SLIDER;
        }

        if (likely (keyfile.has_key (group_name, "Default"))) {
            default_value = (float) keyfile.get_double (group_name, "Default");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing default value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Minimum"))) {
            minimum = (float) keyfile.get_double (group_name, "Minimum");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing minimum value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Maximum"))) {
            maximum = (float) keyfile.get_double (group_name, "Maximum");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing maximum value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Step"))) {
            step = (float) keyfile.get_double (group_name, "Step");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing step value for setting %s", uniform
            );
        }

        if (unlikely (minimum > maximum)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Minimum cannot be larger than maximum for setting %s", uniform
            );
        }

        if (unlikely (default_value < minimum)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Default cannot be smaller than minimum for setting %s", uniform
            );
        }

        if (unlikely (default_value > maximum)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Default cannot be larger than maximum for setting %s", uniform
            );
        }

        return new VideoFilterSettingFloat (
            uniform, data.name, data.description,
            data.starts_section, data.section_title,
            presentation, default_value, minimum, maximum, step
        );
    }

    private VideoFilterSetting try_parse_enum_setting (
        KeyFile keyfile,
        string uniform,
        SharedSettingData data
    ) throws KeyFileError, VideoFilterError {
        var group_name = @"Setting $(uniform)";
        string default_value;
        string[] values;
        string[] value_names;

        if (likely (keyfile.has_key (group_name, "Default"))) {
            default_value = keyfile.get_string (group_name, "Default");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing default value for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "Values"))) {
            values = keyfile.get_string_list (group_name, "Values");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing enum values for setting %s", uniform
            );
        }

        if (likely (keyfile.has_key (group_name, "ValueNames"))) {
            value_names = keyfile.get_locale_string_list (group_name, "ValueNames");
        } else {
            throw new VideoFilterError.INVALID_SETTING (
                "Missing enum value names for setting %s", uniform
            );
        }

        var value_set = new GenericSet<string> (str_hash, str_equal);

        foreach (var value in values) {
            if (unlikely (value in value_set)) {
                throw new VideoFilterError.INVALID_SETTING (
                    "Duplicate value '%s' in setting %s", value, uniform
                );
            }

            value_set.add (value);
        }

        if (unlikely (values.length != value_names.length)) {
            throw new VideoFilterError.INVALID_SETTING (
                "The number of values and value names doesn't match for setting %s",
                uniform
            );
        }

        int index = -1;
        for (int i = 0; i < values.length; i++) {
            if (default_value == values[i]) {
                index = i;
                break;
            }
        }

        if (unlikely (index < 0)) {
            throw new VideoFilterError.INVALID_SETTING (
                "Default value '%s' for setting %s is not a value",
                default_value, uniform
            );
        }

        return new VideoFilterSettingEnum (
            uniform, data.name, data.description,
            data.starts_section, data.section_title,
            index, values, value_names
        );
    }

    private float parse_dimension (
        string dimension_str,
        out VideoFilterDimensionType dimension_type
    ) throws VideoFilterError {
        if (dimension_str == "fill") {
            dimension_type = FILL;
            return 0;
        }

        float value = 0;

        if (unlikely (dimension_regex == null)) {
            try {
                dimension_regex = new Regex ("^([0-9]+(\\.[0-9]+)?)(%|px)$");
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        MatchInfo info;
        if (likely (dimension_regex.match (dimension_str, 0, out info))) {
            string value_str = info.fetch (1);
            string prefix = info.fetch (3);

            if (prefix == "%")
                dimension_type = PERCENTAGE;
            else
                dimension_type = ABSOLUTE;

            value = float.parse (value_str);
        } else {
            throw new VideoFilterError.INVALID_DIMENSION (
                "Invalid dimension: %s", dimension_str
            );
        }

        if (dimension_type == PERCENTAGE)
            return value / 100.0f;

        return value;
    }

    private int parse_dimension_px (string dimension_str) throws VideoFilterError {
        int value = 0;

        if (unlikely (dimension_px_regex == null)) {
            try {
                dimension_px_regex = new Regex ("^([0-9]+)px$");
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        MatchInfo info;
        if (likely (dimension_px_regex.match (dimension_str, 0, out info))) {
            string value_str = info.fetch (1);

            value = int.parse (value_str);
        } else {
            throw new VideoFilterError.INVALID_DIMENSION (
                "Invalid dimension: %s", dimension_str
            );
        }

        return value;
    }

    private Graphene.Vec2 parse_vec2 (string str) throws VideoFilterError {
        if (unlikely (vec2_regex == null)) {
            try {
                vec2_regex = new Regex (
                    "^vec2\\(\\s*" +
                        FLOAT_REGEX + "\\s*,\\s*" +
                        FLOAT_REGEX +
                    "\\s*\\)$"
                );
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        float x, y;

        MatchInfo info;
        if (likely (vec2_regex.match (str, 0, out info))) {
            string x_str = info.fetch (1);
            string y_str = info.fetch (2);

            x = float.parse (x_str);
            y = float.parse (y_str);
        } else {
            throw new VideoFilterError.INVALID_VECTOR (
                "Invalid vec2: %s", str
            );
        }

        Graphene.Vec2 ret = {};
        ret.init (x, y);

        return ret;
    }

    private Graphene.Vec3 parse_vec3 (string str) throws VideoFilterError {
        if (unlikely (vec3_regex == null)) {
            try {
                vec3_regex = new Regex (
                    "^vec3\\(\\s*" +
                        FLOAT_REGEX + "\\s*,\\s*" +
                        FLOAT_REGEX + "\\s*,\\s*" +
                        FLOAT_REGEX +
                    "\\s*\\)$"
                );
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        float x, y, z;

        MatchInfo info;
        if (likely (vec3_regex.match (str, 0, out info))) {
            string x_str = info.fetch (1);
            string y_str = info.fetch (2);
            string z_str = info.fetch (3);

            x = float.parse (x_str);
            y = float.parse (y_str);
            z = float.parse (z_str);
        } else {
            throw new VideoFilterError.INVALID_VECTOR (
                "Invalid vec3: %s", str
            );
        }

        Graphene.Vec3 ret = {};
        ret.init (x, y, z);

        return ret;
    }

    private Graphene.Vec4 parse_vec4 (string str) throws VideoFilterError {
        if (unlikely (vec4_regex == null)) {
            try {
                vec4_regex = new Regex (
                    "^vec4\\(\\s*" +
                        FLOAT_REGEX + "\\s*,\\s*" +
                        FLOAT_REGEX + "\\s*,\\s*" +
                        FLOAT_REGEX + "\\s*,\\s*" +
                        FLOAT_REGEX +
                    "\\s*\\)$"
                );
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        float x, y, z, w;

        MatchInfo info;
        if (likely (vec4_regex.match (str, 0, out info))) {
            string x_str = info.fetch (1);
            string y_str = info.fetch (2);
            string z_str = info.fetch (3);
            string w_str = info.fetch (4);

            x = float.parse (x_str);
            y = float.parse (y_str);
            z = float.parse (z_str);
            w = float.parse (w_str);
        } else {
            throw new VideoFilterError.INVALID_VECTOR (
                "Invalid vec4: %s", str
            );
        }

        Graphene.Vec4 ret = {};
        ret.init (x, y, z, w);

        return ret;
    }

    public File get_file (string file_path) {
        return File.new_build_filename (dir.peek_path (), file_path);
    }

    public Gdk.Texture read_texture (string file_path) throws Error {
        var file = get_file (file_path);

        return ImageUtils.load_from_file (file);
    }

    public string read_file (string file_path) throws Error {
        var file = get_file (file_path);

        uint8[] contents;
        file.load_contents (null, out contents, null);

        return (string) contents;
    }

    private void ensure_file (string file_path) throws VideoFilterError {
        var file = get_file (file_path);

        if (unlikely (!file.query_exists ())) {
            throw new VideoFilterError.INVALID_FILE (
                "File %s doesn't exist", file_path
            );
        }
    }

    public unowned Pass[] get_passes () {
        return passes;
    }

    public unowned Texture[] get_textures () {
        return textures;
    }

    public unowned VideoFilterUniform[]? get_uniforms () {
        return uniforms;
    }

    public unowned VideoFilterMacro[]? get_macros () {
        return macros;
    }

    public unowned VideoFilterSetting? get_setting (string uniform) {
        return uniform_to_setting[uniform];
    }

    public unowned VideoFilterSetting[] get_settings () {
        return settings;
    }

    public Settings create_gsettings () {
        return new Settings.with_path (
            "app.drey.Highscore.video-filter",
            @"/app/drey/Highscore/video-filter/$name/"
        );
    }

    public bool has_settings () {
        return settings.length > 0;
    }

    public static int compare (VideoFilterDescription a, VideoFilterDescription b) {
        return a.display_name.collate (b.display_name);
    }

    public static int compare_internal (VideoFilterDescription a, VideoFilterDescription b) {
        var a_name = a.internal_name ?? a.display_name;
        var b_name = b.internal_name ?? b.display_name;

        return a_name.collate (b_name);
    }
}
