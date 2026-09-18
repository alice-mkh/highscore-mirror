// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

namespace Highscore.GLUtils {
    private static Regex? info_log_regex;

    public void set_active_texture (uint i) requires (i < 32) {
        const GLenum[] CONSTANTS = {
            GL_TEXTURE0,  GL_TEXTURE1,  GL_TEXTURE2,  GL_TEXTURE3,
            GL_TEXTURE4,  GL_TEXTURE5,  GL_TEXTURE6,  GL_TEXTURE7,
            GL_TEXTURE8,  GL_TEXTURE9,  GL_TEXTURE10, GL_TEXTURE11,
            GL_TEXTURE12, GL_TEXTURE13, GL_TEXTURE14, GL_TEXTURE15,
            GL_TEXTURE16, GL_TEXTURE17, GL_TEXTURE18, GL_TEXTURE19,
            GL_TEXTURE20, GL_TEXTURE21, GL_TEXTURE22, GL_TEXTURE23,
            GL_TEXTURE24, GL_TEXTURE25, GL_TEXTURE26, GL_TEXTURE27,
            GL_TEXTURE28, GL_TEXTURE29, GL_TEXTURE30, GL_TEXTURE31,
        };

        glActiveTexture (CONSTANTS[i]);
    }

    private string read_file (File file) throws Error {
        uint8[] contents;
        file.load_contents (null, out contents, null);

        return (string) contents;
    }

    private void preprocess_glsl_file (
        File file,
        GenericArray<string> result,
        GenericArray<string> filenames
    ) throws Error {
        var source = read_file (file);
        var lines = source.split ("\n");

        string name = file.get_basename ();
        int index = filenames.length;

        filenames.add (name);

        result.add (@"// Begin file: $name");
        result.add (@"#line 1 $index");

        for (int i = 0; i < lines.length; i++) {
            var orig = lines[i];
            var line = lines[i].chug ();

            if (line.has_prefix ("#")) {
                var directive = line.substring (1).strip ();
                var parts = directive.split (" ", 2);

                if (parts[0] != "include") {
                    result.add (orig);
                    continue;
                }

                File included_file;

                var filename = parts[1].strip ();
                if (filename.has_prefix ("\"") && filename.has_suffix ("\"")) {
                    // Include file from a relative paths
                    filename = filename.substring (1, filename.length - 2);

                    var dir = file.get_parent ();
                    included_file = File.new_build_filename (dir.peek_path (), filename);
                } else if (filename.has_prefix ("<") && filename.has_suffix (">")) {
                    // Include file from resources
                    filename = filename.substring (1, filename.length - 2);

                    var app = GLib.Application.get_default ();
                    var path = app.get_resource_base_path ();

                    var uri = @"resource://$path/$filename";
                    included_file = File.new_for_uri (uri);
                } else {
                    throw new GLShaderError.PREPROCESSOR_FAILURE (
                        "Malformed include: %s", line
                    );
                }

                preprocess_glsl_file (included_file, result, filenames);

                // Lines start from 1, so the include line is i + 1,
                // and the next one is i + 2
                result.add (@"#line $(i + 2) $index");

                continue;
            }

            result.add (orig);
        }

        result.add (@"// End file: $name");
    }

    public string preprocess_glsl (
        File file,
        GenericArray<string> filenames
    ) throws Error {
        var result = new GenericArray<string> ();

        preprocess_glsl_file (file, result, filenames);

        return string.joinv ("\n", result.data);
    }

    public bool parse_info_log (
        string log,
        out int n_file,
        out int n_line,
        out int n_char,
        out string message
    ) {
        if (unlikely (info_log_regex == null)) {
            try {
                // TODO other drivers may have different output
                info_log_regex = new Regex ("^(\\d+):(\\d+)\\((\\d+)\\):\\s(.*)$");
            } catch (Error e) {
                error (e.message);
            }
        }

        MatchInfo info;
        if (likely (info_log_regex.match (log, 0, out info))) {
            string file_str = info.fetch (1);
            string line_str = info.fetch (2);
            string char_str = info.fetch (3);

            message = info.fetch (4);

            n_file = int.parse (file_str);
            n_line = int.parse (line_str);
            n_char = int.parse (char_str);

            return true;
        }

        n_file = n_line = n_char = 0;
        message = log;

        return false;
    }

    public bool get_is_nvidia () {
        if (is_nvidia == null)
            is_nvidia = get_vendor () == "NVIDIA";

        return is_nvidia;
    }

    private static bool? is_nvidia;

    private static extern string? get_vendor ();
}
