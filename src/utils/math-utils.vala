// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.MathUtils {
    internal Graphene.Matrix get_saturation_matrix (float value) {
        const float R = 0.2126f;
        const float G = 0.7152f;
        const float B = 0.0722f;

        Graphene.Matrix ret = {};

        ret.init_from_float ({
            R + (1 - R) * value, R - R       * value, R - R       * value, 0,
            G - G       * value, G + (1 - G) * value, G - G       * value, 0,
            B - B       * value, B - B       * value, B + (1 - B) * value, 0,
            0,                   0,                   0,                   1
        });

        return ret;
    }
}
