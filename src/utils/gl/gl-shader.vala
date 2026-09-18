// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

public errordomain Highscore.GLShaderError {
    PREPROCESSOR_FAILURE,
    COMPILE_FAILURE,
    LINKING_FAILURE,
}

public class Highscore.GLShader : Object {
    public string[] sources { get; construct; }
    public string[] filenames { get; construct; }

    private GLuint program;
    private HashTable<string, int> uniform_locations;

    public GLShader (
        Gdk.GLContext context,
        string[] sources,
        string[] filenames
    ) throws GLShaderError {
        string[] f = {};

        foreach (var name in filenames)
            f += name;

        Object (sources: sources, filenames: f);

        bool es = context.get_use_es ();
        bool legacy = context.is_legacy ();

        program = init_shader (es, legacy);

        uniform_locations = new HashTable<string, int> (str_hash, str_equal);
    }

    ~GLShader () {
        glDeleteProgram (program);
    }

    private GLuint create_shader (GLenum type, bool es, bool legacy) throws GLShaderError {
        GLuint shader;
        GLint status = GL_FALSE;
        string[] src = {};

        var preamble_builder = new StringBuilder ();

        if (legacy) {
            preamble_builder.append ("#version 130\n");
            preamble_builder.append ("#define LEGACY\n");
        } else if (es) {
            preamble_builder.append ("#version 300 es\n");
            preamble_builder.append ("#define GLES\n");
        } else {
            preamble_builder.append ("#version 330\n");
            preamble_builder.append ("#define CORE\n");
        }

        if (type == GL_VERTEX_SHADER)
            preamble_builder.append ("#define VERTEX\n");
        else
            preamble_builder.append ("#define FRAGMENT\n");

        src += preamble_builder.free_and_steal ();

        foreach (var s in sources)
            src += s;

        shader = glCreateShader (type);
        glShaderSource (shader, src.length, src, null);
        glCompileShader (shader);

        glGetShaderiv (shader, GL_COMPILE_STATUS, (GLint[]) &status);
        if (unlikely (status == GL_FALSE)) {
            GLint log_len = 0;

            glGetShaderiv (shader, GL_INFO_LOG_LENGTH, (GLint[]) &log_len);

            var buffer = new GL.GLubyte[log_len + 1];
            glGetShaderInfoLog (shader, log_len, (GLsizei[]) null, buffer);

            var lines = ((string) buffer).split ("\n");
            var error_builder = new StringBuilder ();

            foreach (var line in lines) {
                int n_file, n_line, n_char;
                string message;

                bool parsed = GLUtils.parse_info_log (
                    line.strip (), out n_file, out n_line, out n_char, out message
                );

                if (parsed && n_file < filenames.length) {
                    error_builder.append_printf (
                        "%s (%d:%d): %s\n",
                        filenames[n_file], n_line, n_char, message
                    );
                } else {
                    error_builder.append_printf ("%s\n", line.strip ());
                }
            }

            throw new GLShaderError.COMPILE_FAILURE (
                "Compile failure in %s shader:\n%s",
                 type == GL_VERTEX_SHADER ? "vertex" : "fragment",
                 error_builder.free_and_steal ()
             );
        }

        return shader;
    }

    private GLuint init_shader (bool es, bool legacy) throws GLShaderError {
        GLuint vertex, fragment;
        GLuint program = 0;
        GLint status = GL_FALSE;

        vertex = create_shader (GL_VERTEX_SHADER, es, legacy);
        if (unlikely (vertex == 0))
            return 0;

        fragment = create_shader (GL_FRAGMENT_SHADER, es, legacy);
        if (unlikely (fragment == 0)) {
            glDeleteShader (vertex);
            return 0;
        }

        program = glCreateProgram ();
        glAttachShader (program, vertex);
        glAttachShader (program, fragment);

        glLinkProgram (program);

        glGetProgramiv (program, GL_LINK_STATUS, (GLint[]) &status);
        if (unlikely (status == GL_FALSE)) {
            GLint log_len = 0;

            glGetProgramiv (program, GL_INFO_LOG_LENGTH, (GLint[]) &log_len);

            var buffer = new GL.GLubyte[log_len + 1];
            glGetProgramInfoLog (program, log_len, (GLsizei[]) null, buffer);

            throw new GLShaderError.LINKING_FAILURE (
                "Linking failure:\n%s",
                 (string) buffer
             );
        }

        glDetachShader (program, vertex);
        glDetachShader (program, fragment);

        glDeleteShader (vertex);
        glDeleteShader (fragment);

        return program;
    }

    public void bind () {
        glUseProgram (program);
    }

    public static void unbind () {
        glUseProgram (0);
    }

    public void set_uniform_bool (string name, bool value) {
        set_uniform_int (name, value ? 1 : 0);
    }

    private inline GLint get_uniform_location (string name) {
        GLint ret;

        if (unlikely (!uniform_locations.lookup_extended (name, null, out ret))) {
            ret = glGetUniformLocation (program, name);
            uniform_locations[name] = ret;
        }

        return ret;
    }

    public void set_uniform_int (string name, int value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        glProgramUniform1i (program, location, value);
    }

    public void set_uniform_int_array (string name, int[] values) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        glProgramUniform1iv (program, location, values.length, values);
    }

    public void set_uniform_float (string name, float value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        glProgramUniform1f (program, location, value);
    }

    public void set_uniform_vec2 (string name, Graphene.Vec2 value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        glProgramUniform2f (program, location, value.get_x (), value.get_y ());
    }

    public void set_uniform_vec3 (string name, Graphene.Vec3 value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        glProgramUniform3f (
            program, location, value.get_x (), value.get_y (), value.get_z ()
        );
    }

    public void set_uniform_vec3_array (string name, Graphene.Vec3[] value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        float[] values = {};

        foreach (var vec in value) {
            values += vec.get_x ();
            values += vec.get_y ();
            values += vec.get_z ();
        }

        glProgramUniform3fv (
            program, location, values.length, values
        );
    }

    public void set_uniform_vec4 (string name, Graphene.Vec4 value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        glProgramUniform4f (
            program, location,
            value.get_x (), value.get_y (), value.get_z (), value.get_w ()
        );
    }

    public void set_uniform_matrix (string name, Graphene.Matrix value) {
        GLint location = get_uniform_location (name);
        if (unlikely (location < 0))
            return;

        float values[16];
        value.to_float (ref values);

        glProgramUniformMatrix4fv (
            program, location, 1, (GLboolean) GL_FALSE, (GLfloat[]) values
        );
    }

    public void set_attribute_pointer (
        string name,
        int size,
        GLenum type,
        bool normalized = false,
        ulong stride = 0,
        ulong offset = 0
    ) {
        var location = glGetAttribLocation (program, name);
        var offset_ptr = (void*) offset;

        glEnableVertexAttribArray (location);
        glVertexAttribPointer (
            location, size, type,
            (GLboolean) (normalized ? GL_TRUE : GL_FALSE),
            (int) stride, (GLvoid[]?) offset_ptr
        );
    }
}
