// This file is part of Highscore. License: GPL-3.0+.

public errordomain Highscore.VideoFilterError {
    INVALID_FILTER,
    MISSING_NAME,
    INVALID_PASSES,
    INVALID_DIMENSION,
    INVALID_FILTER_MODE,
    INVALID_WRAP_MODE,
    INVALID_MODULO,
    INVALID_FILE,
    INVALID_UNIFORM,
    COMPILE_FAILURE,
}

public class Highscore.VideoFilterDescription : Object {
    private static Regex? dimension_regex = null;

    private const GLFilterMode DEFAULT_FILTER = NEAREST;
    private const GLWrapMode DEFAULT_WRAP = BORDER;
    private const int DEFAULT_MODULO = 300;

    public File dir { get; construct; }
    public string name { get; construct; }
    public string display_name { get; private set; }
    public bool is_internal { get; private set; }
    public string[]? authors { get; private set; }
    public string[]? copyright { get; private set; }
    public Gtk.License license { get; private set; }
    public string? license_text { get; private set; }
    public string[]? sources { get; private set; }

    private Pass[] passes;

    public struct Pass {
        float width;
        float height;
        GLFilterMode filter_mode;
        GLWrapMode wrap_mode;
        int modulo;
        string? vertex;
        string? fragment;
        HashTable<string, float?> float_uniforms;
        HashTable<string, int?> int_uniforms;
        HashTable<string, bool?> bool_uniforms;
    }

    public VideoFilterDescription (File dir, string name) throws VideoFilterError {
        Object (dir: dir, name: name);

        try {
            var path = Path.build_filename (dir.peek_path (), @"$name.filter");
            var keyfile = new KeyFile ();
            keyfile.load_from_file (path, KeyFileFlags.NONE);

            if (keyfile.has_key ("Metadata", "Name"))
                display_name = keyfile.get_string ("Metadata", "Name");
            else
                throw new VideoFilterError.MISSING_NAME ("Filter must have a name");

            if (keyfile.has_key ("Metadata", "Internal"))
                is_internal = keyfile.get_boolean ("Metadata", "Internal");
            else
                is_internal = false;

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

            if (keyfile.has_key ("Metadata", "LicencePath")) {
                var license_path = keyfile.get_string ("Metadata", "LicencePath");

                try {
                    license_text = read_file (license_path);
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

                if (n_passes < 1) {
                    throw new VideoFilterError.INVALID_PASSES (
                        "Filter must have 1 or more passes, specified %d", n_passes
                    );
                }
            }

            passes = {};

            for (int i = 0; i < n_passes; i++)
                passes += try_parse_pass (keyfile, i);
        } catch (KeyFileError e) {
            throw new VideoFilterError.INVALID_FILTER ("Invalid filter: %s", e.message);
        } catch (FileError e) {
            throw new VideoFilterError.INVALID_FILTER ("Invalid filter: %s", e.message);
        }

        var last_pass = passes[passes.length - 1];

        if (last_pass.width >= 0 || last_pass.height >= 0) {
            Pass final_pass = {
                -1, -1, DEFAULT_FILTER, DEFAULT_WRAP, DEFAULT_MODULO
            };

            passes += final_pass;
        }
    }

    private Pass try_parse_pass (KeyFile keyfile, int i) throws KeyFileError, VideoFilterError {
        Pass ret = {};
        var group_name = @"Pass $(i + 1)";

        if (keyfile.has_key (group_name, "Width")) {
            string width_str = keyfile.get_string (group_name, "Width");
            ret.width = parse_dimension (width_str);
        } else {
            ret.width = -1;
        }

        if (keyfile.has_key (group_name, "Height")) {
            string height_str = keyfile.get_string (group_name, "Height");
            ret.height = parse_dimension (height_str);
        } else {
            ret.height = -1;
        }

        if (keyfile.has_key (group_name, "Filter")) {
            string filter_str = keyfile.get_string (group_name, "Filter");
            var filter_mode = GLFilterMode.from_string (filter_str);

            if (filter_mode == null) {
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

            if (wrap_mode == null) {
                throw new VideoFilterError.INVALID_WRAP_MODE (
                    "Invalid wrap mode: %s", wrap_str
                );
            } else {
                ret.wrap_mode = wrap_mode;
            }
        } else {
            ret.wrap_mode = DEFAULT_WRAP;
        }

        if (keyfile.has_key (group_name, "Modulo")) {
            ret.modulo = keyfile.get_integer (group_name, "Modulo");

            if (ret.modulo < 1) {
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

        ret.float_uniforms = new HashTable<string, float?> (str_hash, str_equal);
        ret.int_uniforms = new HashTable<string, int?> (str_hash, str_equal);
        ret.bool_uniforms = new HashTable<string, bool?> (str_hash, str_equal);

        string param_group = @"Pass $(i + 1) Uniforms";

        if (keyfile.has_group (param_group)) {
            var keys = keyfile.get_keys (param_group);

            foreach (var key in keys) {
                var str_value = keyfile.get_string (param_group, key).strip ();

                if (str_value == "true") {
                    ret.bool_uniforms[key] = true;
                    continue;
                }

                if (str_value == "false") {
                    ret.bool_uniforms[key] = false;
                    continue;
                }

                try {
                    int value = keyfile.get_integer (param_group, key);

                    ret.int_uniforms[key] = value;
                    continue;
                } catch (Error e) {
                    // Do nothing, we should try it as double as well
                }

                try {
                    double value = keyfile.get_double (param_group, key);

                    ret.float_uniforms[key] = (float) value;
                    continue;
                } catch (Error e) {
                }

                throw new VideoFilterError.INVALID_UNIFORM (
                    "Uniform %s for pass %d has invalid value: %s", key, i + 1, str_value
                );
            }
        }

        return ret;
    }

    private float parse_dimension (string dimension_str) throws VideoFilterError {
        if (dimension_str == "fill")
            return -1;

        float percentage = 0;

        if (dimension_regex == null) {
            try {
                dimension_regex = new Regex ("^([0-9]+(\\.[0-9]+)?)%$");
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        MatchInfo info;
        if (dimension_regex.match (dimension_str, 0, out info)) {
            string percentages_str = info.fetch (1);

            percentage = float.parse (percentages_str);
        } else {
            throw new VideoFilterError.INVALID_DIMENSION (
                "Invalid dimension: %s", dimension_str
            );
        }

        return percentage / 100.0f;
    }

    public string read_file (string file_path) throws Error {
        var file = File.new_build_filename (dir.peek_path (), file_path);

        uint8[] contents;
        file.load_contents (null, out contents, null);

        return (string) contents;
    }

    private void ensure_file (string file_path) throws VideoFilterError {
        var file = File.new_build_filename (dir.peek_path (), file_path);

        if (!file.query_exists ()) {
            throw new VideoFilterError.INVALID_FILE (
                "File %s doesn't exist", file_path
            );
        }
    }

    public Pass[] get_passes () {
        return passes;
    }

    public static int compare (VideoFilterDescription a, VideoFilterDescription b) {
        return a.name.collate (b.name);
    }
}
