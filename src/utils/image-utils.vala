// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.ImageUtils {
    private static string[]? mime_types = null;
    private static HashTable<string, string>? extensions = null;

    public Gdk.Texture? load_from_file (File file) throws Error {
        var loader = new Gly.Loader (file);
        var image = loader.load ();
        var frame = image.next_frame ();
        if (frame == null)
            return null;

        return GlyGtk4.frame_get_texture (frame);
    }

    public void init_glycin () {
        if (mime_types == null)
            mime_types = Gly.Loader.get_mime_types ();
    }

    public string[] get_mime_types () {
        return mime_types;
    }

    public bool is_opaque (Gdk.MemoryFormat format) {
        switch (format) {
            case R8G8B8:
            case B8G8R8:
            case R16G16B16:
            case R16G16B16_FLOAT:
            case R32G32B32_FLOAT:
            case G8:
            case G16:
            case B8G8R8X8:
            case X8R8G8B8:
            case R8G8B8X8:
            case X8B8G8R8:
                return true;
            default:
                return false;
        }
    }

    public string? get_extension_for_mime_type (string mime_type) {
        if (extensions == null) {
            extensions = new HashTable<string, string> (str_hash, str_equal);

            extensions["image/apng"] = "apng";
            extensions["image/avif"] = "avif";
            extensions["image/bmp"] = "bmp";
            extensions["image/gif"] = "gif";
            extensions["image/heif"] = "heic";
            extensions["image/jpeg"] = "jpg";
            extensions["image/jxl"] = "jxl";
            extensions["image/png"] = "png";
            extensions["image/qoi"] = "qoi";
            extensions["image/svg+xml"] = "svg";
            extensions["image/svg+xml-compressed"] = "svgz";
            extensions["image/svg+xml-compressed"] = "svgz";
            extensions["image/svg+xml-compressed"] = "svgz";
            extensions["image/tiff"] = "tif";
            extensions["image/vnd.microsoft.icon"] = "ico";
            extensions["image/webp"] = "webp";
            extensions["image/x-dds"] = "dds";
            extensions["image/x-exr"] = "exr";
            extensions["image/x-portable-anymap"] = "pnm";
            extensions["image/x-portable-bitmap"] = "pbm";
            extensions["image/x-portable-graymap"] = "pgm";
            extensions["image/x-portable-pixmap"] = "ppm";
            extensions["image/x-portable-pixmap"] = "ppm";
            extensions["image/x-qoi"] = "qoi";
            extensions["image/x-tga"] = "tga";
        }

        if (mime_type in extensions)
            return extensions[mime_type];

        return null;
    }
}
